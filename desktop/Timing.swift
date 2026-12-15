import SwiftUI

enum TimingUnit:String,CaseIterable {
    case frames="Frames",seconds="Seconds",timecode="Timecode"
}
struct TimeBase {
    let rate:Double
    let drop:Bool
    var nominal:Int {Int(rate.rounded())}
    var skip:Int {drop ? nominal/15:0}
    var supported:Bool {
        rate.isFinite && rate>=1 && rate<100 &&
        (!drop || abs(rate-30000/1001)<0.001 || abs(rate-60000/1001)<0.001)
    }
    func display(_ frame:Int,_ unit:TimingUnit)->String {
        guard supported,frame>=0,frame<=100_000_000 else {return ""}
        switch unit {
        case .frames:return String(frame)
        case .seconds:return String(format:"%.6f",locale:Locale(identifier:"en_US_POSIX"),Double(frame)/rate)
        case .timecode:
            let minute=nominal*60-skip,block=minute*10+skip
            let missing=9*(frame/block)+max(0,(frame%block-skip)/minute)
            let label=frame+missing*skip
            let s=label/nominal
            return String(format:drop ? "%02d:%02d:%02d;%02d":"%02d:%02d:%02d:%02d",s/3600,(s/60)%60,s%60,label%nominal)
        }
    }
    func parse(_ raw:String,_ unit:TimingUnit)->Int? {
        guard supported else {return nil}
        let text=raw.trimmingCharacters(in:.whitespacesAndNewlines)
        switch unit {
        case .frames:
            guard let value=Int(text),(0...100000000).contains(value) else {return nil}
            return value
        case .seconds:
            guard let seconds=Double(text),(0...100000000).contains(seconds*rate) else {return nil}
            return Int((seconds*rate).rounded())
        case .timecode:
            let parts=text.split(whereSeparator:{$0==":" || $0==";"}).compactMap{Int($0)}
            guard parts.count==4,(0..<24).contains(parts[0]),(0..<60).contains(parts[1]),
                  (0..<60).contains(parts[2]),(0..<nominal).contains(parts[3]) else {return nil}
            let minutes=parts[0]*60+parts[1]
            let frame=(minutes*60+parts[2])*nominal+parts[3]-skip*(minutes-minutes/10)
            return display(frame,unit)==text ? frame:nil
        }
    }
}
struct TimingSheet:View {
    @ObservedObject var model:Studio
    @Environment(\.dismiss) var dismiss
    @State var unit=TimingUnit.frames
    @State var values=[String](repeating:"",count:6)
    @State var error=""
    let labels=["Clip start","Clip end (exclusive)","Entrance start","Entrance end","Exit start","Exit end"]
    var time:TimeBase {TimeBase(rate:model.context?.fps ?? 24,drop:model.context?.drop ?? false)}
    func parse()->[Int]? {
        let frames=values.compactMap{time.parse($0,unit)}
        guard frames.count==6 else {error="Check all six values and the timecode separators.";return nil}
        error="";return frames
    }
    func apply() {
        guard let f=parse() else {return}
        var d=model.selected
        d.start=f[0];d.stop=f[1];d.entrance.first=f[2];d.entrance.last=f[3];d.exit.first=f[4];d.exit.last=f[5]
        guard d.valid,d.duration<=36000,d.start>=(model.context?.start ?? 0),d.stop<=(model.context?.stop ?? 100000000) else {
            error="Check the timeline range, keyframes, word starts and stage order.";return
        }
        model.selected=d;model.frame=d.entrance.last;dismiss()
    }
    var body:some View {
        VStack(alignment:.leading,spacing:12) {
            Text("Precise timing").font(.headline)
            Picker("Units",selection:Binding(get:{unit},set:{new in
                if let f=parse() {values=f.map{time.display($0,new)};unit=new}
            })) {
                ForEach(TimingUnit.allCases,id:\.self){Text($0.rawValue).tag($0)}
            }.pickerStyle(.segmented)
            Text("Clip times use the timeline clock. Motion starts at local frame zero.").font(.caption)
            ForEach(labels.indices,id:\.self){i in
                if i==2 {Divider()}
                HStack {
                    Text(labels[i]);Spacer()
                    TextField(labels[i],text:$values[i]).monospacedDigit().frame(width:152)
                }
            }
            if !error.isEmpty {Text(error).foregroundStyle(Color.amberInk)}
            HStack {
                Button("Cancel"){dismiss()}.keyboardShortcut(.cancelAction)
                Spacer()
                Button("Apply"){apply()}.keyboardShortcut(.defaultAction)
            }
        }.frame(width:370).padding(20).onAppear {
            let d=model.selected
            values=[d.start,d.stop,d.entrance.first,d.entrance.last,d.exit.first,d.exit.last].map{String($0)}
        }
    }
}
