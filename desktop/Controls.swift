import SwiftUI
struct SymbolButton:View {
    var icon:String
    var label:String
    var action:()->Void
    init(_ icon:String,_ label:String,_ action:@escaping ()->Void) {
        self.icon=icon;self.label=label;self.action=action
    }
    var body:some View {
        Button(action:action) {IconGlyph(icon:icon,on:false)}
            .buttonStyle(.plain).help(label).accessibilityLabel(label)
    }
}
/// One size for every toolbar icon: a 14 pt symbol centred in a 24 pt square.
struct IconGlyph:View {
    let icon:String
    let on:Bool
    @Environment(\.isEnabled) private var enabled
    var body:some View {
        Image(systemName:icon).font(.system(size:14,weight:.regular)).imageScale(.medium)
            .frame(width:24,height:24)
            .foregroundStyle(on ? Color.steel : enabled ? Color.primary : Color.secondary.opacity(0.5))
            .background(on ? Color.steel.opacity(0.18):.clear,in:RoundedRectangle(cornerRadius:5))
            .contentShape(Rectangle())
    }
}
/// An on/off toolbar icon that looks like SymbolButton, tinted when on.
struct ToggleIcon:View {
    @Binding var isOn:Bool
    let icon:String
    let label:String
    init(_ icon:String,_ label:String,isOn:Binding<Bool>) {self.icon=icon;self.label=label;_isOn=isOn}
    var body:some View {
        Button {isOn.toggle()} label:{IconGlyph(icon:icon,on:isOn)}
            .buttonStyle(.plain).help(label).accessibilityLabel(label)
            .accessibilityValue(isOn ? "On":"Off")
    }
}
struct NumberBox:View {
    let name:String
    @Binding var number:Int
    init(_ name:String,_ number:Binding<Int>) {self.name=name;_number=number}
    var body:some View {
        HStack(spacing:4) {
            Text(name).foregroundStyle(.secondary)
            TextField(name,value:$number,format:.number.grouping(.never))
                .multilineTextAlignment(.trailing).monospacedDigit().frame(minWidth:38)
        }
    }
}
struct MotionStrip:View {
    @ObservedObject var clock:PreviewClock
    init(model:Studio) {
        self.model=model
        self.clock=model.clock
    }
    @ObservedObject var model:Studio
    func jump(_ position:Int) {
        model.playing=false
        model.frame=min(count,max(0,position))
    }
    var tc:String {
        TimeBase(rate:model.context?.fps ?? 24,drop:model.context?.drop ?? false)
            .display(model.selected.start+model.frame,.timecode)
    }
    var count:Int {max(1,model.selected.duration-1)}
    func point(_ frame:Int,_ width:Double)->Double {clamp(Double(frame)/Double(count))*width}
    func grip(_ value:Binding<Int>,_ w:Double,_ label:String)->some View {
        RoundedRectangle(cornerRadius:1).fill(Color.white.opacity(0.8)).frame(width:3,height:19)
            .contentShape(Rectangle().inset(by:-5)).position(x:point(value.wrappedValue,w),y:27)
            .gesture(DragGesture(minimumDistance:1,coordinateSpace:.named("strip")).onChanged { v in
                let f=Int((clamp(v.location.x/w)*Double(count)).rounded())
                value.wrappedValue=f;model.frame=f
            }).accessibilityLabel(label)
    }
    var body:some View {
        let d=model.selected
        VStack(spacing:6) {
            HStack(spacing:7) {
                SymbolButton(model.sequence ? "rectangle.stack.fill":"rectangle","Preview all included titles"){model.playing=false;model.sequence.toggle()}
                SymbolButton("backward.end.fill","First frame"){jump(0)}
                SymbolButton("backward.frame.fill","Previous frame"){jump(model.frame-1)}
                SymbolButton(model.playing ? "pause.fill":"play.fill","Preview"){model.playing.toggle()}
                SymbolButton("forward.frame.fill","Next frame"){jump(model.frame+1)}
                SymbolButton("forward.end.fill","Last frame"){jump(count)}
                Text(tc).monospacedDigit().help("Timeline timecode")
                Spacer()
                Text("\(model.frame) / \(count)").monospacedDigit()
            }
            HStack {
                Text("Entrance  \(d.entrance.first)–\(d.entrance.last)    Hold  \(max(0,d.exit.first-d.entrance.last))    Exit  \(d.exit.first)–\(d.exit.last)")
                    .foregroundStyle(.secondary).monospacedDigit()
                Spacer()
            }
            GeometryReader { g in
                let w=max(1,g.size.width)
                ZStack(alignment:.topLeading) {
                    Rectangle().fill(Color.bed).frame(height:20).offset(y:17)
                    ForEach([d.entrance,d.exit].indices,id:\.self) { i in
                        let s=i==0 ? d.entrance : d.exit
                        Rectangle().fill(i==0 ? Color.steel.opacity(0.55) : Color.mintInk.opacity(0.55))
                            .frame(width:max(0,point(s.last,w)-point(s.first,w)),height:20).offset(x:point(s.first,w),y:17)
                    }
                    Rectangle().fill(.clear).contentShape(Rectangle()).gesture(
                        DragGesture(minimumDistance:0).onChanged { event in
                            model.playing=false
                            model.frame=Int((clamp(event.location.x/w)*Double(count)).rounded())
                        })
                    ForEach(Array(Set((d.keys ?? []).map(\.frame))),id:\.self){f in
                        Image(systemName:"diamond.fill").font(.system(size:8)).foregroundStyle(Color.steel)
                            .position(x:point(f,w),y:8).allowsHitTesting(false)
                    }
                    ForEach(Array(Set(d.layers.map{$0.accent?.first ?? $0.onset})),id:\.self){f in
                        Rectangle().fill(Color.mintInk).frame(width:2,height:5)
                            .position(x:point(f,w),y:41).allowsHitTesting(false)
                    }
                    grip($model.selected.entrance.first,w,"Entrance start")
                    grip($model.selected.entrance.last,w,"Entrance end")
                    grip($model.selected.exit.first,w,"Exit start")
                    grip($model.selected.exit.last,w,"Exit end")
                    Rectangle().fill(Color.amberInk).frame(width:1,height:42).offset(x:point(model.frame,w)).allowsHitTesting(false)
                }.coordinateSpace(name:"strip")
            }.frame(height:44)
        }.padding(14).background(Color.surface)
            .task(id:model.playing) {
                guard model.playing else {return}
                let begin=ProcessInfo.processInfo.systemUptime, fps=model.context?.fps ?? 24, base=model.frame
                while !Task.isCancelled && model.playing {
                    if NSApp.isHidden || NSApp.windows.allSatisfy({!$0.occlusionState.contains(.visible)}) {
                        model.playing=false;break
                    }
                    let elapsed=Int((ProcessInfo.processInfo.systemUptime-begin)*fps)
                    if model.sequence {
                        let bounds=model.sequenceBounds
                        let span=max(1,bounds.upperBound-bounds.lowerBound+1)
                        let start=max(0,model.selected.start+base-bounds.lowerBound)
                        model.frame=bounds.lowerBound+(start+elapsed)%span-model.selected.start
                    } else {
                        model.frame=(max(0,base)+elapsed) % (count+1)
                    }
                    try? await Task.sleep(for:.milliseconds(Int(1000/min(60,fps))))
                }
            }
    }
}
