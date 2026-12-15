import SwiftUI
import UniformTypeIdentifiers

struct Plan:Encodable {
    struct Entry:Encodable,Identifiable {
        var id:UUID {title.id}
        let title:Draft
        let display:String
        let lane:Int
        let previous:UUID?
        let overlap:Int
        let directionLinked:Bool
        let holdFrames:Int
        let timingEvidence:String
        let available:Bool
    }
    let schema=1
    let bounds="Absolute frames, exclusive end. Lanes are new tracks above existing video."
    let width,height:Int
    let fps:Double
    let drop:Bool
    let timelineStart,timelineStop:Int
    let entries:[Entry]
    var lanes:Int {entries.map(\.lane).max() ?? 0}
    init(_ context:Context?,_ titles:[Draft]) {
        width=context?.width ?? 1920;height=context?.height ?? 1080
        fps=context?.fps ?? 24;drop=context?.drop ?? false
        let start=context?.start ?? 0,end=context?.stop ?? 100000000
        timelineStart=start;timelineStop=end
        var ends=[Int](),lanes=Array(repeating:0,count:titles.count)
        // Same stable half-open ordering used by typevelle.jobs.allocate.
        for i in titles.indices.sorted(by:{(titles[$0].start,titles[$0].stop)<(titles[$1].start,titles[$1].stop)}) {
            let lane=ends.firstIndex(where:{$0<=titles[i].start}) ?? ends.count
            if lane==ends.count {ends.append(titles[i].stop)} else {ends[lane]=titles[i].stop}
            lanes[i]=lane+1
        }
        let order=titles.indices.sorted{titles[$0].start<titles[$1].start}
        var prior:Draft?,group:Draft?
        var relationships=[UUID:Draft]()
        for i in order {
            if group?.start != titles[i].start {prior=group;group=titles[i]}
            relationships[titles[i].id]=prior
        }
        entries=titles.enumerated().map { i,d in
            let prev=relationships[d.id]
            let linked=d.follows && ["drift","slide"].contains(prev?.exit.kind ?? "") && (prev?.exit.distance ?? 0)>0
            let evidence=d.sourceCues?.first.map{"\($0.provider) · \(d.precision)"} ?? d.precision
            return Entry(title:d,display:d.layers.isEmpty ? d.text:d.layers.map(\.text).joined(separator:" "),
                         lane:lanes[i],previous:prev?.id,overlap:max(0,min(d.stop,prev?.stop ?? d.start)-d.start),
                         directionLinked:linked,holdFrames:max(0,d.exit.first-d.entrance.last),
                         timingEvidence:evidence,available:d.valid && d.start>=start && d.stop<=end && d.duration<=36000)
        }
    }
    func data() throws ->Data {
        let encoder=JSONEncoder()
        encoder.outputFormatting=[.prettyPrinted,.sortedKeys]
        return try encoder.encode(self)
    }
}
extension Studio {
    func exportPlan() {
        let panel=NSSavePanel()
        panel.allowedContentTypes=[.json];panel.nameFieldStringValue="Typevelle Plan.json"
        panel.message="Includes the selected dialogue and timing. Keep the file private."
        guard panel.runModal() == .OK,let url=panel.url else {return}
        do {
            try Plan(context,approved).data().write(to:url,options:.atomic)
            status="Exported included titles"
        } catch {status="Could not export this plan."}
    }
}
struct AnalysisSettings:View {
    @ObservedObject var model:Studio
    @Environment(\.dismiss) var dismiss
    var body:some View {
        Form {
            Stepper("\(model.editorial.density) titles per minute",value:$model.editorial.density,in:1...120)
            Stepper("Up to \(model.editorial.maxWords) words",value:$model.editorial.maxWords,in:1...25)
            Stepper("Gap \(model.editorial.gap,specifier:"%.2f") s",value:$model.editorial.gap,in:0...10,step:0.25)
            Stepper("Lines · \(model.editorial.lines ?? 1)",value:Binding(get:{model.editorial.lines ?? 1},set:{model.editorial.lines=$0}),in:1...4)
            HStack {
                NumberBox("Min frames",Binding(get:{model.editorial.minimum ?? 4},set:{model.editorial.minimum=min(36000,max(4,$0))}))
                NumberBox("Max",Binding(get:{model.editorial.maximum ?? 36000},set:{model.editorial.maximum=min(36000,max(4,$0))}))
            }
            HStack {
                Text("Motion")
                Slider(value:Binding(get:{model.editorial.intensity ?? 1},set:{model.editorial.intensity=$0}),in:0...2)
                Text(model.editorial.intensity ?? 1,format:.percent)
            }
            if model.editorial.mode=="Captions" {
                Toggle("Highlight spoken words",isOn:Binding(get:{model.editorial.highlight==true},set:{model.editorial.highlight=$0}))
                Text("Captions follow all speech in range. Density and gap apply to ranked modes.").font(.caption)
            }
            TextField("Priority terms, comma separated",text:$model.editorial.terms)
            if let context=model.context {
                HStack {
                    NumberBox("From",Binding(get:{model.editorial.lower ?? context.start},set:{model.editorial.lower=max(context.start,$0)}))
                    NumberBox("Until",Binding(get:{model.editorial.upper ?? context.stop},set:{model.editorial.upper=min(context.stop,$0)}))
                }
                HStack {
                    Button("Full timeline"){model.editorial.lower=nil;model.editorial.upper=nil}
                    Spacer()
                    Button("Add range as title"){model.manualRange();dismiss()}
                }
            }
            HStack {
                Spacer()
                Button("Done"){model.saveDrafts();dismiss()}.keyboardShortcut(.defaultAction)
            }
        }.padding(20).frame(width:420)
    }
}
