import SwiftUI
struct SymbolButton:View {
    var icon:String
    var label:String
    var action:()->Void
    init(_ icon:String,_ label:String,_ action:@escaping ()->Void) {
        self.icon=icon;self.label=label;self.action=action
    }
    var body:some View {
        Button(action:action) {Image(systemName:icon).frame(width:20,height:20).contentShape(Rectangle())}
            .buttonStyle(.plain).help(label).accessibilityLabel(label)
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
struct StageControls:View {
    @Binding var stage:Stage
    var label:String
    var compact:Bool
    var body:some View {
        VStack(alignment:.leading,spacing:8) {
            Picker(label,selection:$stage.kind) {
                ForEach(Stage.kinds,id:\.self) {Text($0.capitalized).tag($0)}
            }
            if !compact {
                HStack {NumberBox("First",$stage.first);NumberBox("Last",$stage.last)}
                Picker("Easing",selection:$stage.curve) {
                    ForEach(Stage.curves,id:\.self){Text($0.capitalized).tag($0)}
                }
                Picker("Opacity",selection:$stage.opacity_curve) {
                    ForEach(Stage.curves,id:\.self){Text($0.capitalized).tag($0)}
                }
            }
            if ["drift","slide"].contains(stage.kind) {
                HStack(spacing:10) {
                    Grid(horizontalSpacing:4,verticalSpacing:4) {
                        ForEach(0..<3) { row in
                            GridRow {
                                ForEach(0..<3) { col in
                                    let angle=Double([135,90,45,180,-1,0,225,270,315][row*3+col])
                                    if angle<0 {Circle().fill(.secondary).frame(width:4,height:4)}
                                    else {
                                        Button {stage.angle=angle} label:{
                                            Image(systemName:"arrow.right").rotationEffect(.degrees(-angle))
                                                .frame(width:16,height:16)
                                                .foregroundStyle(stage.angle==angle ? Color.steel : .secondary)
                                        }.buttonStyle(.plain).accessibilityLabel("Travel \(Int(angle)) degrees")
                                    }
                                }
                            }
                        }
                    }
                    VStack(alignment:.leading) {
                        TextField("Angle",value:$stage.angle,format:.number).monospacedDigit()
                        Slider(value:$stage.distance,in:0...0.5).accessibilityLabel("Distance")
                        Text("\(stage.distance*100,specifier:"%.1f")% of height").foregroundStyle(.secondary)
                    }
                }
            }
        }
    }
}
struct Inspector:View {
    @ObservedObject var model:Studio
    var title:Binding<Draft> { $model.selected }
    func position(_ label:String,_ key:WritableKeyPath<Draft,Double>,_ pixels:Int) -> some View {
        let scale=model.pixels ? Double(pixels) : 1
        return HStack {
            Text(label).foregroundStyle(.secondary)
            TextField(label,value:Binding(get:{model.selected[keyPath:key]*scale},set:{model.selected[keyPath:key]=clamp($0/scale)}),
                      format:.number.precision(.fractionLength(0...4)).grouping(.never))
                .monospacedDigit().multilineTextAlignment(.trailing)
        }
    }
    var transform:some View {
        HStack {
            Grid(horizontalSpacing:3,verticalSpacing:3) {
                ForEach(0..<3) { r in
                    GridRow {
                        ForEach(0..<3) { c in
                            let x=[0.1,0.5,0.9][c],y=[0.1,0.5,0.9][r]
                            Button {model.selected.x=x; model.selected.y=y} label:{
                                RoundedRectangle(cornerRadius:2)
                                    .fill(model.selected.x==x && model.selected.y==y ? Color.steel : Color.white.opacity(0.18))
                                    .frame(width:14,height:12)
                            }.buttonStyle(.plain).accessibilityLabel("Align row \(r+1) column \(c+1)")
                        }
                    }
                }
            }
            VStack {
                HStack {
                    position("X",\.x,model.context?.width ?? 1920)
                    position("Y",\.y,model.context?.height ?? 1080)
                }
                Picker("Units",selection:$model.pixels) {
                    Text("Relative").tag(false);Text("Pixels").tag(true)
                }.pickerStyle(.segmented).labelsHidden()
            }
        }
    }
    var fontControls:some View {
        VStack(alignment:.leading,spacing:8) {
            if model.selected.layers.isEmpty {
                TextField("Title",text:title.text,axis:.vertical).lineLimit(1...5)
            }
            HStack {
                Picker("Font",selection:title.style.font) {
                    ForEach(TypeStyle.families,id:\.self) {Text($0).tag($0)}
                }.labelsHidden()
                .onChange(of:model.selected.style.font) {_,font in
                    if !TypeStyle.faces(font).contains(model.selected.style.face) {
                        model.selected.style.face=font=="Open Sans" ? "Semibold" : "Regular"
                    }
                }
                ColorPicker("Fill",selection:title.style.tint,supportsOpacity:false).labelsHidden()
            }
            Picker("Face",selection:title.style.face) {
                ForEach(TypeStyle.faces(model.selected.style.font),id:\.self){Text($0).tag($0)}
            }
            HStack {
                Text("Size")
                Slider(value:title.style.size,in:0.005...0.35)
                TextField("Size",value:title.style.size,format:.number.precision(.fractionLength(3))).frame(width:56)
            }
            if !model.compact {
                HStack {
                    Text("Tracking")
                    Slider(value:title.style.tracking,in:0.4...2)
                    Text(model.selected.style.tracking,format:.number.precision(.fractionLength(2))).monospacedDigit()
                }
            }
        }
    }
    var body:some View {
        ScrollView {
            VStack(alignment:.leading,spacing:12) {
                HStack {
                    Text("Inspector").fontWeight(.semibold)
                    Spacer()
                    Toggle("Include",isOn:title.approved).toggleStyle(.checkbox)
                }
                if model.selected.layers.isEmpty {fontControls}
                if model.selected.layers.isEmpty {
                    Toggle("Count from zero during entrance",isOn:Binding(get:{model.selected.count==true},set:{model.selected.count=$0}))
                    if !model.selected.numberValid {Text("Enter a whole number from 0 to 9999999.").foregroundStyle(Color.amberInk)}
                }
                WordInspector(model:model)
                Picker("Render",selection:Binding(get:{model.selected.profile},set:{value in
                    if model.selected.profile != value {
                        model.selected.quality=value;model.selected.approved=false
                        model.status="Profile changed · review and include again"
                    }
                })) {
                    ForEach(["Performance","Balanced","Cinematic"],id:\.self){Text($0).tag($0)}
                }
                if model.selected.profile=="Performance" {
                    Text("Single layer only. Use Balanced for stacks.").foregroundStyle(Color.amberInk)
                } else if model.selected.profile=="Cinematic" {
                    Text("Adds motion blur in Resolve. Preview omits blur.").foregroundStyle(Color.amberInk)
                }
                Divider()
                Text("Position").fontWeight(.medium)
                transform
                HStack {NumberBox("In",title.start);NumberBox("Out",title.stop)}
                if !model.selected.valid {
                    Text("Check title length, position and motion ranges.").foregroundStyle(Color.amberInk)
                }
                Divider()
                Toggle("Follow previous exit",isOn:Binding(get:{model.selected.follows},set:{model.selected.followPrevious=$0}))
                if model.resolved(model.selected).entrance != model.selected.entrance {
                    Text("Linked entrance · \(model.resolved(model.selected).entrance.angle,specifier:"%.1f")°").foregroundStyle(Color.steel)
                }
                StageControls(stage:Binding(get:{model.resolved(model.selected).entrance},set:{ stage in
                    let previous=model.resolved(model.selected).entrance
                    if previous.angle != stage.angle || previous.kind != stage.kind {model.selected.followPrevious=false}
                    model.selected.entrance=stage
                }),label:"Entrance",compact:model.compact)
                Divider()
                StageControls(stage:title.exit,label:"Exit",compact:model.compact)
                HStack {
                    NumberBox("Overlap",$model.overlap)
                    Button("Crossfade next") {model.dissolve()}
                }
                Button("Aim exit toward next title"){model.guideNext()}
                if !model.compact { KeyEditor(model:model).id(model.selected.id) }
                Button("Fit motion to duration") { model.selected.fit(model.selected.duration) }
                    .disabled(model.selected.duration<4)
            }.padding(14)
        }.background(Color.surface)
    }
}
struct MotionStrip:View {
    @ObservedObject var clock:PreviewClock
    init(model:Studio) {
        self.model=model
        self.clock=model.clock
    }
    @ObservedObject var model:Studio
    @State private var initial:Int?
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
            HStack(spacing:12) {
                SymbolButton(model.sequence ? "rectangle.stack.fill":"rectangle","Preview all included titles"){model.playing=false;model.sequence.toggle()}
                SymbolButton("backward.end.fill","First frame"){model.frame=0}
                SymbolButton(model.playing ? "pause.fill":"play.fill","Preview"){model.playing.toggle()}
                SymbolButton("forward.end.fill","Last frame"){model.frame=count}
                Text("Frame \(model.frame) / \(count)").monospacedDigit()
                Spacer()
                Text("In  \(d.entrance.first)–\(d.entrance.last)    Hold  \(max(0,d.exit.first-d.entrance.last))    Out  \(d.exit.first)–\(d.exit.last)")
                    .foregroundStyle(.secondary).monospacedDigit()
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
                let begin=Date(), fps=model.context?.fps ?? 24, base=model.frame
                while !Task.isCancelled && model.playing {
                    if NSApp.isHidden || NSApp.windows.allSatisfy({!$0.occlusionState.contains(.visible)}) {
                        model.playing=false;break
                    }
                    let elapsed=Int(Date().timeIntervalSince(begin)*fps)
                    if model.sequence {
                        let bounds=model.sequenceBounds
                        let span=max(1,bounds.upperBound-bounds.lowerBound+1)
                        model.frame=bounds.lowerBound+elapsed%span-model.selected.start
                    } else {
                        model.frame=(max(0,base)+elapsed) % (count+1)
                    }
                    try? await Task.sleep(for:.milliseconds(Int(1000/min(60,fps))))
                }
            }
    }
}
