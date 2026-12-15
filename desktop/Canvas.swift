import SwiftUI

extension Color {
    static let graphite = Color(white:0.138)
    static let surface = Color(red:0.15,green:0.154,blue:0.17)
    static let bed = Color(red:0.092,green:0.096,blue:0.106)
    static let steel = Color(red:0.56,green:0.67,blue:0.82)
    static let mintInk = Color(red:0.52,green:0.73,blue:0.60)
    static let amberInk = Color(red:0.86,green:0.69,blue:0.46)
}
func clamp(_ x:Double) -> Double { min(1,max(0,x)) }
func eased(_ curve:String, _ u:Double) -> Double {
    if u <= 0 || u >= 1 { return clamp(u) }
    switch curve {
    case "in": return u*u
    case "out": return 1-pow(1-u,2)
    case "in-out": return u < 0.5 ? 2*u*u : 1-2*pow(1-u,2)
    case "cubic": return 1-pow(1-u,3)
    case "quartic": return 1-pow(1-u,4)
    case "exponential": return (1-pow(2,-10*u))/(1-pow(2,-10))
    case "smoothstep": return u*u*(3-2*u)
    case "overshoot": return 1+pow(u-1,2)*(2.5*u-1)
    case "back": return u*u*(2.5*u-1)
    case "spring": return 1-exp(-7*u)*cos(3 * .pi * u)
    default: return u
    }
}
struct Pose {
    let x,y,size,opacity,angle,tracking:Double
    let text:String
    init(_ item:Draft,_ frame:Int,_ aspect:Double) {
        let incoming = frame <= item.entrance.last
        let s = incoming ? item.entrance : item.exit
        let u = Double(frame-s.first)/Double(max(1,s.last-s.first))
        let p = eased(s.curve,u), alpha = eased(s.opacity_curve,u)
        let a = incoming ? 1-p : p
        let d = ["slide","drift"].contains(s.kind) ? a*s.distance*(incoming ? -1 : 1) : 0
        x = item.x + item.sample("X",frame) + d*cos(s.angle * .pi/180)/aspect
        y = item.y + item.sample("Y",frame) - d*sin(s.angle * .pi/180)
        opacity = clamp(item.sample("Opacity1",frame) * (["none","slide","write"].contains(s.kind) ? 1 : clamp(incoming ? alpha : 1-alpha)))
        let scale = s.kind == "scale" ? 0.32 : (s.kind == "pop" ? 0.16 : 0)
        size = item.sample("Size",frame)*item.style.size*(1-scale*a+(s.kind == "pop" ? 0.065*sin(.pi*a) : 0))
        angle = (s.kind == "turn" ? (incoming ? 8 : -8)*a : 0) - item.sample("AngleZ",frame)
        tracking = item.sample("CharacterSpacing",frame)*(item.style.tracking + (s.kind == "tracking" ? 0.32*a : 0))
        let label=item.label(frame)
        text = s.kind == "write" ? String(label.prefix(Int((clamp(1-a)*Double(label.count)).rounded()))) : label
    }
}
struct Artwork: View {
    @ObservedObject var model:Studio
    let item:Draft
    let w,h:Double
    let selected:Bool
    let localFrame:Int
    var word:Int?=nil
    @State private var origin:CGPoint?
    @State private var originalSize:Double?
    var pose:Pose { Pose(item,localFrame,w/h) }
    func snap(_ value:Double,_ length:Double) -> Double {
        if model.snap && !NSEvent.modifierFlags.contains(.option) {
            for edge in [0.0,0.05,0.1,0.5,0.9,0.95,1.0] where abs(edge-value)*length<5 {return edge}
        }
        return clamp(value)
    }
    var drag:some Gesture {
        DragGesture(minimumDistance:1).onChanged { v in
            guard selected else { return }
            if let word,model.wordIndex==word, NSEvent.modifierFlags.contains(.shift) {
                let layer=model.selected.layers[word]
                if origin==nil {origin=CGPoint(x:layer.dx,y:layer.dy)}
                model.selected.words?[word].dx=origin!.x+v.translation.width/w
                model.selected.words?[word].dy=origin!.y+v.translation.height/h
                return
            }
            if origin == nil { origin=CGPoint(x:model.selected.x,y:model.selected.y) }
            let o=origin!
            model.selected.x=snap(o.x+v.translation.width/w,w)
            model.selected.y=snap(o.y+v.translation.height/h,h)
        }.onEnded { _ in origin=nil }
    }
    var handle:some View {
        Rectangle().fill(Color.steel).frame(width:8,height:8)
            .contentShape(Rectangle().inset(by:-5))
            .gesture(DragGesture().onChanged { v in
                if originalSize == nil { originalSize=item.style.size }
                let size=min(0.45,max(0.005,originalSize!+v.translation.width/w*0.4))
                if let word {model.selected.words?[word].style.size=size}
                else {model.selected.style.size=size}
            }.onEnded { _ in originalSize=nil })
            .accessibilityLabel("Resize title")
    }
    var body:some View {
        let p = pose
        let fontSize = max(1,p.size*w*0.59)
        Group {
            if item.style.hasFinish {
                FinishedLabel(style:item.style,pose:p,size:fontSize).fixedSize().allowsHitTesting(false)
            } else {
                Text(verbatim:p.text.isEmpty ? " " : p.text)
                    .font(.custom(item.style.previewName(),size:fontSize))
                    .tracking((p.tracking-1)*fontSize*0.55)
                    .foregroundStyle(item.style.tint)
                    .multilineTextAlignment(.center).fixedSize()
            }
        }
            .opacity(p.opacity).padding(5)
            .overlay {
                if selected && (word==nil || word==model.wordIndex) && !model.playing {
                    Rectangle().stroke(Color.steel.opacity(0.85),lineWidth:1)
                }
            }
            .contentShape(Rectangle()).gesture(drag)
            .onTapGesture {
                if let i=model.drafts.firstIndex(where:{$0.id==item.id}),i != model.index {model.select(i)}
                if let word {model.wordIndex=word}
            }
            .overlay(alignment:.bottomTrailing) {
                if selected && (word==nil || word==model.wordIndex) && !model.playing { handle.offset(x:4,y:4) }
            }
            .rotationEffect(.degrees(p.angle)).position(x:p.x*w,y:p.y*h)
    }
}
struct StageCanvas:View {
    @ObservedObject var clock:PreviewClock
    init(model:Studio) {
        self.model=model
        self.clock=model.clock
    }
    @ObservedObject var model:Studio
    @State private var panStart:CGSize?
    @FocusState private var focused:Bool
    func guides(_ w:Double,_ h:Double) -> some View {
        ZStack {
            ForEach([0.8,0.9],id:\.self) { scale in
                Rectangle().stroke(.white.opacity(0.21),style:StrokeStyle(lineWidth:0.6,dash:[4,4]))
                    .frame(width:w*scale,height:h*scale)
            }
            Path { line in
                line.move(to:CGPoint(x:w/2,y:0));line.addLine(to:CGPoint(x:w/2,y:h))
                line.move(to:CGPoint(x:0,y:h/2));line.addLine(to:CGPoint(x:w,y:h/2))
            }.stroke(.white.opacity(0.15),lineWidth:0.6)
        }.allowsHitTesting(false)
    }
    func canvas(_ w:Double,_ h:Double) -> some View {
        ZStack {
            Color.black
            if let img=model.reference { Image(nsImage:img).resizable().allowsHitTesting(false) }
            if model.guides && !model.playing { guides(w,h) }
            if model.paths && !model.playing {
                Path { line in
                    for f in [0,model.selected.entrance.last,model.selected.duration-1] {
                        let p=Pose(model.resolved(model.selected),f,w/h)
                        let point=CGPoint(x:p.x*w,y:p.y*h)
                        if f==0 {line.move(to:point)} else {line.addLine(to:point)}
                    }
                }.stroke(Color.amberInk,style:StrokeStyle(lineWidth:1,dash:[3,3]))
            }
            ForEach(model.drafts) { item in
                let at = model.selected.start+model.frame
                let selected = item.id==model.selected.id
                let inRange=item.start<=at && at<item.stop
                if (selected && (!model.sequence || inRange)) || (item.approved && inRange) {
                    let effective=model.resolved(item)
                    if item.layers.isEmpty {
                        Artwork(model:model,item:effective,w:w,h:h,selected:selected,localFrame:at-item.start)
                    } else {
                        ForEach(Array(item.layers.enumerated()),id:\.element.id) { i,layer in
                            Artwork(model:model,item:effective.child(layer,frame:at-item.start),w:w,h:h,selected:selected,localFrame:at-item.start,word:i)
                        }
                    }
                }
            }
        }.frame(width:w,height:h).clipped()
    }
    var body:some View {
        GeometryReader { geo in
            let aspect=model.context?.aspect ?? 16/9.0
            let pad:Double=model.compact ? 8 : 22
            let fit=max(1,min(geo.size.width-pad*2,(geo.size.height-pad*2)*aspect))
            let width=fit*model.zoom
            ZStack {
                Color.bed
                canvas(width,width/aspect).offset(model.pan)
            }.frame(width:geo.size.width,height:geo.size.height).clipped()
                .focusable().focusEffectDisabled().focused($focused)
                .simultaneousGesture(TapGesture().onEnded { focused=true })
                .gesture(DragGesture().onChanged { v in
                    if panStart==nil {panStart=model.pan}
                    model.pan=CGSize(width:panStart!.width+v.translation.width,height:panStart!.height+v.translation.height)
                }.onEnded { _ in panStart=nil })
                .onKeyPress(keys:[.leftArrow,.rightArrow,.upArrow,.downArrow]) { press in
                    let step:Double=press.modifiers.contains(.shift) ? 10 : 1
                    let dx=step/Double(model.context?.width ?? 1920)
                    let dy=step/Double(model.context?.height ?? 1080)
                    switch press.key {
                    case .leftArrow:model.selected.x=clamp(model.selected.x-dx)
                    case .rightArrow:model.selected.x=clamp(model.selected.x+dx)
                    case .upArrow:model.selected.y=clamp(model.selected.y-dy)
                    default:model.selected.y=clamp(model.selected.y+dy)
                    }
                    return .handled
                }
                .onDeleteCommand {model.deleteSelected()}
                .onKeyPress(.space) { model.playing.toggle();return .handled }
                .onKeyPress("f") { model.pan = .zero; model.zoom=1;return .handled }
                .overlay(alignment:.topLeading) {
                    if !model.compact {
                        Text(model.reference == nil ? "Preview" : "Reference  ·  \(model.referenceFrame ?? 0)")
                            .font(.caption2).foregroundStyle(.secondary).padding(6).allowsHitTesting(false)
                    }
                }
        }
    }
}
