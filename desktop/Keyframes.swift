import SwiftUI

struct MotionKey:Codable,Equatable {
    var channel:String
    var frame:Int
    var value:Double
    var curve:String
    static let options=["X","Y","Size","AngleZ","Opacity1","CharacterSpacing","End"]
    static func label(_ c:String)->String {
        ["X":"X offset","Y":"Y offset","Size":"Scale","AngleZ":"Rotation °","Opacity1":"Opacity","CharacterSpacing":"Tracking","End":"Text reveal"][c] ?? c
    }
    static func limits(_ c:String)->ClosedRange<Double> {
        switch c {
        case "Opacity1","End": return 0...1
        case "Size": return 0.1...4
        case "CharacterSpacing": return 0.1...3
        case "AngleZ": return -360...360
        default: return -1...1
        }
    }
    static func neutral(_ c:String)->Double {["X","Y","AngleZ"].contains(c) ? 0:1}
}
extension Draft {
    var keysValid:Bool {
        let list=keys ?? []
        return list.count<=128 && Set(list.map{$0.channel+":"+String($0.frame)}).count==list.count &&
        list.allSatisfy { key in
            MotionKey.options.contains(key.channel) && key.frame>=0 && key.frame<duration &&
            MotionKey.limits(key.channel).contains(key.value) && Stage.curves.contains(key.curve)
        }
    }
    func sample(_ channel:String,_ frame:Int)->Double {
        guard let keys else {return MotionKey.neutral(channel)}
        let list=keys.filter{$0.channel==channel}.sorted{$0.frame<$1.frame}
        guard var previous=list.first else {return MotionKey.neutral(channel)}
        if frame<=previous.frame {return previous.value}
        for next in list.dropFirst() {
            if frame<=next.frame {
                let t=Double(frame-previous.frame)/Double(max(1,next.frame-previous.frame))
                return previous.value+(next.value-previous.value)*eased(previous.curve,t)
            }
            previous=next
        }
        return previous.value
    }
}
struct KeyEditor:View {
    @ObservedObject var model:Studio
    @State var channel="X"
    @State var value=0.0
    @State var curve="linear"
    @State var old:Int?
    @State var at=0
    func place() {
        var keys=model.selected.keys ?? []
        if let old {keys.removeAll{$0.channel==channel && $0.frame==old}}
        keys.removeAll{$0.channel==channel && $0.frame==at}
        keys.append(MotionKey(channel:channel,frame:at,value:value,curve:curve))
        var d=model.selected;d.keys=keys
        guard d.keysValid else {model.status="Check keyframe range and value.";return}
        model.selected=d;model.frame=at;old=nil
    }
    var body:some View {
        DisclosureGroup("Custom keyframes") {
            VStack(alignment:.leading,spacing:8) {
                Picker("Property",selection:$channel) {
                    ForEach(MotionKey.options,id:\.self){Text(MotionKey.label($0)).tag($0)}
                }.onChange(of:channel){_,c in value=MotionKey.neutral(c);old=nil}
                HStack {NumberBox("Frame",$at); Button("Here"){at=model.frame}}
                HStack {
                    Slider(value:$value,in:MotionKey.limits(channel)).accessibilityLabel("Key value")
                    TextField("Value",value:$value,format:.number.precision(.fractionLength(0...4))).frame(width:66)
                }
                Picker("Curve",selection:$curve) {
                    ForEach(Stage.curves,id:\.self){Text($0.capitalized).tag($0)}
                }
                HStack {
                    Button(old==nil ? "Add or replace":"Move or update"){place()}
                    if let old {
                        Button("Remove") {
                            model.selected.keys?.removeAll{$0.frame==old && $0.channel==channel}
                            self.old=nil
                        }
                    }
                }
                ForEach((model.selected.keys ?? []).filter{$0.channel==channel}.sorted{$0.frame<$1.frame},id:\.frame) { key in
                    Button {
                        at=key.frame;old=at;value=key.value;curve=key.curve;model.frame=at
                    } label:{
                        HStack {
                            Image(systemName:"diamond.fill")
                            Text("\(key.frame)   ·   \(key.value,specifier:"%.3f")   ·   \(key.curve)")
                        }
                    }.buttonStyle(.plain)
                }
            }.padding(.top,5)
        }
    }
}
