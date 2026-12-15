import SwiftUI

enum Handoff:String,CaseIterable,Codable {
    case cut="Hard cut",fade="Sequential fades",dissolve="Crossfade",travel="Synchronized travel",match="Match position",scale="Paired scale"
    func pair(_ a:Draft,_ b:Draft,length:Int,delay:Int,aspect:Double)->(Draft,Draft)? {
        guard (2...36000).contains(length),(0...36000).contains(delay),a.valid,b.valid,
              a.start>=0,b.start>a.start,b.stop<100000000,aspect>0 else {return nil}
        var x=a,y=b
        let offset=b.start-a.start
        let sequential=self == .cut || self == .fade
        let n=self == .cut ? 2:length
        let first=sequential ? offset-n:offset
        let wait=self == .cut ? 0:delay
        guard first>=a.entrance.last,wait+n-1<=b.exit.first else {return nil}
        let kind:String
        switch self {
        case .cut:kind="none"
        case .scale:kind="scale"
        case .travel,.match:kind="drift"
        default:kind="fade"
        }
        x.stop=b.start+(sequential ? 0:n)
        x.exit=Stage(kind:kind,first:first,last:first+n-1,angle:a.exit.angle,distance:a.exit.distance)
        y.entrance=Stage(kind:kind,first:wait,last:wait+n-1,angle:a.exit.angle,distance:a.exit.distance)
        if self == .match {
            let dx=(b.x-a.x)*aspect,dy=a.y-b.y
            let distance=hypot(dx,dy)
            guard distance>0 && distance<=2 else {return nil}
            let angle=atan2(dy,dx)*180 / .pi
            x.exit.angle=angle;y.entrance.angle=angle
            x.exit.distance=distance;y.entrance.distance=distance
        }
        if self == .travel && x.exit.distance==0 {return nil}
        y.followPrevious=(self == .travel || self == .match)
        x.approved=true;x.nextTitle=y.id;x.handoff=self
        guard x.valid,y.valid else {return nil}
        return (x,y)
    }
}
extension Studio {
    func transition(_ kind:Handoff,delay:Int=0) {
        guard let i=drafts.indices.filter({drafts[$0].approved && drafts[$0].start>selected.start})
                .min(by:{drafts[$0].start<drafts[$1].start}) else {
            status="Include a later title first.";return
        }
        guard let (a,b)=kind.pair(selected,drafts[i],length:overlap,delay:delay,aspect:context?.aspect ?? 1),
              a.stop <= (context?.stop ?? Int.max) else {
            status="Check stage length, delay, offsets and available frames.";return
        }
        var plan=drafts
        plan[index]=a;plan[i]=b;drafts=plan
        frame=(a.exit.first+a.exit.last)/2
        status=kind.rawValue+" · two independent titles"
    }
}
struct TransitionControls:View {
    @ObservedObject var model:Studio
    @State var kind=Handoff.dissolve
    @State var delay=0
    var body:some View {
        VStack(alignment:.leading) {
            Picker("Transition",selection:$kind) {
                ForEach(Handoff.allCases,id:\.self){Text($0.rawValue).tag($0)}
            }
            if kind != .cut {
                HStack {NumberBox("Length",$model.overlap);NumberBox("Delay",$delay)}
                Text("Frames per stage. Delay shifts the next entrance inside its clip.").font(.caption).foregroundStyle(.secondary)
            }
            Button("Apply to next included title"){model.transition(kind,delay:delay)}
            if let next=model.selected.nextTitle,let i=model.drafts.firstIndex(where:{$0.id==next}) {
                Text("Paired with title \(i+1) · \(model.selected.handoff?.rawValue ?? "")").font(.caption)
                Button("Unlink and keep timing"){
                    model.selected.nextTitle=nil;model.selected.handoff=nil
                    model.drafts[i].followPrevious=false
                }
            }
        }
    }
}
