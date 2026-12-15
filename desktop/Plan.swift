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
    var fps:Double {max(1,model.context?.fps ?? 24)}
    func seconds(_ get:@escaping ()->Int?,_ set:@escaping (Int?)->Void,_ fallback:Double)->Binding<Double> {
        Binding(get:{Double(get() ?? Int(fallback*fps))/fps},set:{set(min(36000,max(4,Int(($0*fps).rounded()))))})
    }
    var range:Binding<String> {
        Binding(get:{
            guard let c=model.context else {return "Whole timeline"}
            let e=model.editorial
            let minute=Int((60*fps).rounded())
            if e.lower==nil && e.upper==nil {return "Whole timeline"}
            if e.lower==c.start && e.upper==c.start+minute {return "First minute"}
            return "Custom"
        },set:{choice in
            guard let c=model.context else {return}
            let minute=Int((60*fps).rounded())
            switch choice {
            case "First minute": model.editorial.lower=c.start;model.editorial.upper=min(c.stop,c.start+minute)
            case "Next minute from playhead":
                model.editorial.lower=max(c.start,c.playhead);model.editorial.upper=min(c.stop,max(c.start,c.playhead)+minute)
            default: model.editorial.lower=nil;model.editorial.upper=nil
            }
        })
    }
    var body:some View {
        Form {
            Section("Where") {
                Picker("Range",selection:range) {
                    Text("Whole timeline").tag("Whole timeline")
                    Text("First minute").tag("First minute")
                    Text("Next minute from playhead").tag("Next minute from playhead")
                    if range.wrappedValue=="Custom" {Text("Custom").tag("Custom")}
                }
                if let c=model.context,model.editorial.lower != nil || model.editorial.upper != nil {
                    Text("\(model.clock(model.editorial.lower ?? c.start)) to \(model.clock(model.editorial.upper ?? c.stop))")
                        .foregroundStyle(.secondary).monospacedDigit()
                }
            }
            Section("How many") {
                Stepper("\(model.editorial.density) titles per minute",value:$model.editorial.density,in:1...120)
                Stepper("At most \(model.editorial.maxWords) words each",value:$model.editorial.maxWords,in:1...25)
                Stepper("At least \(model.editorial.gap,specifier:"%.2g") s between titles",value:$model.editorial.gap,in:0...10,step:0.25)
            }
            Section("Look") {
                Stepper("\(model.editorial.lines ?? 1) line\((model.editorial.lines ?? 1)==1 ? "":"s") for one-line titles",
                        value:Binding(get:{model.editorial.lines ?? 1},set:{model.editorial.lines=$0}),in:1...4)
                LabeledContent("Shortest title") {
                    Stepper("\(seconds({model.editorial.minimum},{model.editorial.minimum=$0},1.5).wrappedValue,specifier:"%.1f") s",
                            value:seconds({model.editorial.minimum},{model.editorial.minimum=$0},1.5),in:0.5...10,step:0.5)
                }
                LabeledContent("Motion strength") {
                    Slider(value:Binding(get:{model.editorial.intensity ?? 1},set:{model.editorial.intensity=$0}),in:0...2)
                }
                if model.editorial.mode=="Captions" {
                    Toggle("Highlight each word as it's spoken",isOn:Binding(get:{model.editorial.highlight==true},set:{model.editorial.highlight=$0}))
                }
            }
            Section("Priority words") {
                TextField("For example: FX5, autofocus, price",text:$model.editorial.terms)
                Text("Lines with these words are favoured.").font(.caption).foregroundStyle(.secondary)
            }
            HStack {
                Button("Add whole range as one title"){model.manualRange();dismiss()}
                    .disabled(model.editorial.lower==nil && model.editorial.upper==nil)
                Spacer()
                Button("Done"){model.saveDrafts();dismiss()}.keyboardShortcut(.defaultAction)
            }
        }.formStyle(.grouped).padding(8).frame(width:440)
    }
}
