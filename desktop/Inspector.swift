import SwiftUI
import AppKit

/// Named easing pairs. Entrances start fast and settle; exits mirror them
/// (slow start, accelerating), so one title's exit and the next title's
/// entrance read as a single S-curve.
enum Feel:String,CaseIterable {
    case snappy="Snappy", smooth="Smooth", bouncy="Bouncy", even="Even"
    func curve(entering:Bool)->String {
        switch self {
        case .snappy: return entering ? "exponential":"in-exponential"
        case .smooth: return entering ? "cubic":"in-cubic"
        case .bouncy: return entering ? "overshoot":"back"
        case .even: return "linear"
        }
    }
    static func of(_ curve:String,entering:Bool)->Feel? {
        allCases.first{$0.curve(entering:entering)==curve}
    }
    var help:String {
        switch self {
        case .snappy: return "Fast start, long settle. Exits mirror it."
        case .smooth: return "Gentle ease"
        case .bouncy: return "Overshoots, then settles"
        case .even: return "Constant speed"
        }
    }
}
extension Stage {
    static func title(_ kind:String)->String {
        ["none":"None","fade":"Fade","slide":"Slide","drift":"Drift and fade","scale":"Scale","pop":"Pop",
         "tracking":"Letter spacing","write":"Type on","turn":"Turn"][kind] ?? kind.capitalized
    }
    var travels:Bool {["slide","drift"].contains(kind)}
}

/// Section header used throughout the inspector.
struct SectionLabel:View {
    let text:String
    init(_ text:String) {self.text=text}
    var body:some View {
        Text(text).font(.system(size:11,weight:.semibold)).foregroundStyle(.secondary)
            .textCase(.uppercase).padding(.top,4)
    }
}
struct Row<Content:View>:View {
    let label:String
    @ViewBuilder var content:Content
    init(_ label:String,@ViewBuilder content:()->Content) {self.label=label;self.content=content()}
    var body:some View {
        HStack(spacing:8) {
            Text(label).foregroundStyle(.secondary).frame(width:58,alignment:.leading)
            content
        }
    }
}

struct DirectionPad:View {
    @Binding var angle:Double
    var body:some View {
        Grid(horizontalSpacing:2,verticalSpacing:2) {
            ForEach(0..<3) { row in
                GridRow {
                    ForEach(0..<3) { col in
                        let a=Double([135,90,45,180,-1,0,225,270,315][row*3+col])
                        if a<0 {
                            Circle().fill(.secondary.opacity(0.5)).frame(width:4,height:4).frame(width:20,height:20)
                        } else {
                            Button {angle=a} label:{
                                Image(systemName:"arrow.right").rotationEffect(.degrees(-a))
                                    .frame(width:20,height:20)
                                    .background(angle==a ? Color.steel.opacity(0.25):.clear,in:RoundedRectangle(cornerRadius:4))
                                    .foregroundStyle(angle==a ? Color.steel : .secondary)
                            }.buttonStyle(.plain).help("Move \(Self.name(a))").accessibilityLabel("Move \(Self.name(a))")
                        }
                    }
                }
            }
        }
    }
    static func name(_ a:Double)->String {
        [0:"right",45:"up and right",90:"up",135:"up and left",180:"left",225:"down and left",270:"down",315:"down and right"][a] ?? "at \(Int(a))°"
    }
}

struct FeelPicker:View {
    @Binding var curve:String
    let entering:Bool
    var body:some View {
        let current=Feel.of(curve,entering:entering)
        Picker("Feel",selection:Binding(get:{current?.rawValue ?? "Custom"},set:{name in
            if let f=Feel(rawValue:name) {curve=f.curve(entering:entering)}
        })) {
            ForEach(Feel.allCases,id:\.self){Text($0.rawValue).tag($0.rawValue).help($0.help)}
            if current==nil {Text("Custom").tag("Custom")}
        }.pickerStyle(.segmented).labelsHidden()
    }
}

/// The everyday controls for one stage: style, feel, length and direction.
struct StageBasics:View {
    @Binding var stage:Stage
    let entering:Bool
    var limit:Int
    var body:some View {
        VStack(alignment:.leading,spacing:8) {
            Row("Style") {
                Picker("Style",selection:$stage.kind) {
                    ForEach(Stage.kinds,id:\.self){Text(Stage.title($0)).tag($0)}
                }.labelsHidden()
            }
            if stage.kind != "none" {
                VStack(alignment:.leading,spacing:4) {
                    Text("Feel").foregroundStyle(.secondary)
                    FeelPicker(curve:$stage.curve,entering:entering).frame(maxWidth:.infinity)
                }
                Row("Length") {
                    Stepper(value:Binding(get:{stage.last-stage.first},set:{n in
                        stage.last=stage.first+min(max(1,n),max(1,limit))
                    }),in:1...max(1,limit)) {
                        Text("\(stage.last-stage.first) frames").monospacedDigit()
                    }
                }
            }
            if stage.travels {
                Row("Direction") {
                    DirectionPad(angle:$stage.angle)
                    VStack(alignment:.leading,spacing:2) {
                        Slider(value:$stage.distance,in:0...0.5).accessibilityLabel("Travel distance")
                        Text("Travel \(stage.distance*100,specifier:"%.0f")% of height").font(.caption).foregroundStyle(.secondary)
                        if ![0.0,45,90,135,180,225,270,315].contains(stage.angle) {
                            Text("Custom angle \(stage.angle,specifier:"%.0f")°").font(.caption).foregroundStyle(Color.steel)
                        }
                    }
                }
            }
        }
    }
}
struct StageExact:View {
    @Binding var stage:Stage
    let label:String
    var body:some View {
        VStack(alignment:.leading,spacing:6) {
            Text(label).fontWeight(.medium)
            HStack {NumberBox("Starts",$stage.first);NumberBox("Ends",$stage.last)}
            Picker("Curve",selection:$stage.curve) {
                ForEach(Stage.curves,id:\.self){Text($0).tag($0)}
            }
            Picker("Fade curve",selection:$stage.opacity_curve) {
                ForEach(Stage.curves,id:\.self){Text($0).tag($0)}
            }
            if stage.travels {
                Row("Angle") {TextField("Angle",value:$stage.angle,format:.number).monospacedDigit()}
            }
        }
    }
}

extension Studio {
    /// Edits every word of a stacked title together, keeping each word's size.
    var sharedStyle:Binding<TypeStyle> {
        Binding(get:{
            let d=self.selected
            return d.layers.first(where:{!$0.main})?.style ?? d.layers.first?.style ?? d.style
        },set:{value in
            guard var words=self.selected.words else {self.selected.style=value;return}
            let before=words.first(where:\.main)?.style.color
            let base=words.first(where:{!$0.main})?.style.color
            for i in words.indices {
                let size=words[i].style.size,color=words[i].style.color
                words[i].style=value;words[i].style.size=size
                // A big word with its own colour keeps it.
                if words[i].main,let before,before != base {words[i].style.color=color}
            }
            self.selected.words=words
        })
    }
    /// Scales a stacked title as a whole, relative to its largest word.
    var sharedSize:Binding<Double> {
        Binding(get:{
            self.selected.layers.map(\.style.size).max() ?? self.selected.style.size
        },set:{value in
            guard var words=self.selected.words,let top=words.map(\.style.size).max(),top>0 else {
                self.selected.style.size=value;return
            }
            let k=value/top
            for i in words.indices {words[i].style.size=min(0.45,max(0.005,words[i].style.size*k))}
            self.selected.words=words
        })
    }
    var editingWord:Bool {wordScope && selected.layers.indices.contains(wordIndex)}
    static func colorName(_ rgb:[Double])->String {
        [[1.0,1,1]:"White",[0.827,0.675,0.486]:"Warm bronze",[0.557,0.663,0.808]:"Steel blue",[0.831,0.482,0.482]:"Coral"][rgb] ??
            String(format:"#%02X%02X%02X",Int(rgb[0]*255),Int(rgb[1]*255),Int(rgb[2]*255))
    }
    /// Color of the big (main) words in a stack.
    var bigWordColor:Binding<[Double]> {
        Binding(get:{self.selected.layers.first(where:\.main)?.style.color ?? [1,1,1]},set:{rgb in
            guard var words=self.selected.words else {return}
            for i in words.indices where words[i].main {words[i].style.color=rgb}
            self.selected.words=words
        })
    }
    func focusWord(_ i:Int?) {
        if let i,selected.layers.indices.contains(i) {wordIndex=i;wordScope=true}
        else {wordScope=false}
    }
}

struct Inspector:View {
    @ObservedObject var model:Studio
    @State private var precise=false
    @State private var advanced=false
    @State private var naming=false
    @State private var library=false
    var title:Binding<Draft> { $model.selected }
    static let lookHelp=["stack":"Small words above and below the big word.",
                         "line":"One line, big word larger. Words appear as they're spoken.",
                         "column":"Left-aligned lines, big word on its own line.",
                         "cascade":"Lines step down to the right, big word on its own line.",
                         "plain":"Plain text without a big word."]
    var styleMenu:some View {
        Menu("Style") {
            Section("Apply to this title") {
                ForEach(model.presets+Preset.originals){p in Button(p.name){model.apply(p)}}
            }
            Divider()
            Button("Save as new style…"){model.presetName="";naming=true}
            Button("Manage styles…"){library=true}
        }.fixedSize().help("Reuse a saved look: type, position and motion")
            .alert("Save style",isPresented:$naming) {
                TextField("Name",text:$model.presetName)
                Button("Cancel",role:.cancel){}
                Button("Save"){model.savePreset()}
            } message:{Text("Saves this title's type, position and motion. The words aren't saved.")}
            .sheet(isPresented:$library) {
                VStack(alignment:.leading,spacing:10) {
                    Text("Styles").font(.title3.weight(.medium))
                    PresetBrowser(model:model)
                    HStack {Spacer();Button("Done"){library=false}.keyboardShortcut(.defaultAction)}
                }.padding(18).frame(width:420,height:480)
            }
    }

    var summary:String {
        let d=model.selected
        let text=d.layers.isEmpty ? d.text:d.layers.map(\.text).joined(separator:" ")
        return text.replacingOccurrences(of:"\n",with:" ")
    }
    var header:some View {
        VStack(alignment:.leading,spacing:10) {
            HStack(alignment:.firstTextBaseline) {
                Text(verbatim:summary).fontWeight(.semibold).lineLimit(1).truncationMode(.tail)
                Spacer()
                styleMenu
                Toggle("Include",isOn:title.approved).toggleStyle(.checkbox)
                    .help("Included titles are added to Resolve when you review")
            }
            if !model.selected.layers.isEmpty {
                FlowLayout(spacing:4) {
                    chip("All words",on:!model.editingWord){model.focusWord(nil)}
                    ForEach(Array(model.selected.layers.enumerated()),id:\.element.id) {i,w in
                        chip(w.text,on:model.editingWord && model.wordIndex==i){model.focusWord(i)}
                    }
                }
                Text(model.editingWord ? "Editing one word. Press Esc on the preview for the whole title." :
                        "Editing all words. Pick a word, or double-click it in the preview.")
                    .font(.caption).foregroundStyle(.secondary)
            }
            Picker("Section",selection:$model.inspectorTab) {
                ForEach(["Text","Layout","Motion"],id:\.self){Text($0).tag($0)}
            }.pickerStyle(.segmented).labelsHidden().frame(maxWidth:.infinity)
        }
    }
    func chip(_ text:String,on:Bool,_ action:@escaping ()->Void)->some View {
        Button(action:action) {
            Text(verbatim:text).lineLimit(1).padding(.horizontal,8).padding(.vertical,3)
                .background(on ? Color.steel.opacity(0.9):Color.white.opacity(0.08),in:RoundedRectangle(cornerRadius:5))
                .foregroundStyle(on ? Color.black:.primary)
        }.buttonStyle(.plain)
    }

    // MARK: Text
    @ViewBuilder var textTab:some View {
        if model.editingWord {
            let word=model.wordBinding(model.wordIndex)
            SectionLabel("Word")
            TextField("Word",text:word.text)
            if word.wrappedValue.main {
                Text("This is the big word.").font(.caption).foregroundStyle(.secondary)
            } else {
                Button("Make this the big word"){model.stack(hero:model.wordIndex)}
            }
            SectionLabel("Type")
            FontControls(model:model,style:word.style)
            Row("Size") {Slider(value:word.style.size,in:0.005...0.42)}
            Row("Spacing") {Slider(value:word.style.tracking,in:0.4...2)}
            AccentControl(word:word)
            FinishControls(style:word.style,text:word.text)
        } else {
            SectionLabel("Look")
            Picker("Look",selection:Binding(get:{model.selected.layers.isEmpty ? "plain":(model.selected.look ?? "stack")},set:{look in
                model.stack(hero:model.selected.layers.firstIndex(where:\.main),look:look)
            })) {
                ForEach(WordLayout.looks,id:\.self){Text(WordLayout.name($0)).tag($0)}
                if model.selected.layers.isEmpty {Text("Plain").tag("plain")}
            }.pickerStyle(.segmented).labelsHidden()
            HStack {
                Text(Self.lookHelp[model.selected.layers.isEmpty ? "plain":(model.selected.look ?? "stack")] ?? "")
                    .font(.caption).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
                Spacer(minLength:4)
                Menu("More") {
                    Button("Plain text"){model.selected.words=nil;model.selected.look=nil;model.wordScope=false}
                        .disabled(model.selected.layers.isEmpty)
                    Divider()
                    Button("Captions with active word"){model.selected.words=nil;model.captionSelection()}
                    ForEach(LayoutKind.allCases,id:\.self){layout in Button(layout.rawValue){model.selected.words=nil;model.layout(layout)}}
                }.fixedSize().help("Plain text, captions, comparisons, chapters and lower thirds")
            }
            if model.selected.layers.isEmpty {
                TextField("Title text",text:title.text,axis:.vertical).lineLimit(1...5)
                if model.selected.text.allSatisfy(\.isNumber) || model.selected.count==true {
                    Toggle("Count up from zero",isOn:Binding(get:{model.selected.count==true},set:{model.selected.count=$0}))
                    if !model.selected.numberValid {Text("Use a whole number up to 9,999,999.").foregroundStyle(Color.amberInk)}
                }
            }
            SectionLabel("Type")
            let style=model.selected.layers.isEmpty ? title.style:model.sharedStyle
            FontControls(model:model,style:style)
            Row("Size") {
                Slider(value:model.selected.layers.isEmpty ? title.style.size:model.sharedSize,in:0.005...0.35)
            }
            Row("Spacing") {Slider(value:style.tracking,in:0.4...2)}
            if model.selected.layers.contains(where:\.main) {
                SectionLabel("Big word")
                HStack(alignment:.center,spacing:8) {
                    FlowLayout(spacing:6,lineSpacing:6) {
                        ForEach(Array(model.palette.enumerated()),id:\.offset) { i,rgb in
                            SwatchButton(rgb:rgb,name:Studio.colorName(rgb),on:model.bigWordColor.wrappedValue==rgb) {
                                model.bigWordColor.wrappedValue=rgb
                            }.contextMenu {
                                Button("Change Color…"){ColorPanel.shared.edit(rgb){new in
                                    if model.palette.indices.contains(i) {model.palette[i]=new}
                                    model.bigWordColor.wrappedValue=new
                                }}
                                Button("Remove Swatch",role:.destructive){model.palette.remove(at:i)}
                                    .disabled(model.palette.count<=1)
                            }
                        }
                        if model.palette.count<Studio.paletteLimit {
                            Button {
                                // The swatch appears with the first colour picked, so
                                // pressing + again without picking adds nothing.
                                var slot:Int?
                                ColorPanel.shared.edit(model.bigWordColor.wrappedValue){new in
                                    if let i=slot,model.palette.indices.contains(i) {model.palette[i]=new}
                                    else if model.palette.count<Studio.paletteLimit,!model.palette.contains(new) {
                                        model.palette.append(new);slot=model.palette.count-1
                                    }
                                    model.bigWordColor.wrappedValue=new
                                }
                            } label:{
                                Circle().strokeBorder(Color.white.opacity(0.35),style:StrokeStyle(lineWidth:1,dash:[2,2]))
                                    .frame(width:20,height:20)
                                    .overlay(Image(systemName:"plus").font(.system(size:9,weight:.semibold)).foregroundStyle(.secondary))
                                    .padding(2)
                            }.buttonStyle(.plain).help("Add a color (up to \(Studio.paletteLimit) in total)").accessibilityLabel("Add color")
                        }
                    }
                    Spacer(minLength:0)
                    ColorPicker("Big word color",selection:Binding(get:{TypeStyle(color:model.bigWordColor.wrappedValue).tint},
                        set:{var t=TypeStyle();t.tint=$0;model.bigWordColor.wrappedValue=t.color}),supportsOpacity:false).labelsHidden()
                }
                Text("Colors the largest word. Up to \(Studio.paletteLimit) swatches · right-click one to change or remove it.")
                    .font(.caption).foregroundStyle(.secondary)
            }
            if model.selected.layers.isEmpty {FinishControls(style:title.style,text:title.text)}
        }
    }

    // MARK: Layout
    func position(_ label:String,_ key:WritableKeyPath<Draft,Double>,_ pixels:Int) -> some View {
        let scale=model.pixels ? Double(pixels) : 1
        return HStack(spacing:4) {
            Text(label).foregroundStyle(.secondary)
            TextField(label,value:Binding(get:{model.selected[keyPath:key]*scale},set:{model.selected[keyPath:key]=clamp($0/scale)}),
                      format:.number.precision(.fractionLength(0...(model.pixels ? 0:3))).grouping(.never))
                .monospacedDigit().multilineTextAlignment(.trailing)
        }
    }
    @ViewBuilder var layoutTab:some View {
        if model.editingWord {
            let word=model.wordBinding(model.wordIndex)
            SectionLabel("Offset from title")
            HStack {
                Text("X").foregroundStyle(.secondary)
                TextField("Word X",value:word.dx,format:.number.precision(.fractionLength(3))).monospacedDigit()
                Text("Y").foregroundStyle(.secondary)
                TextField("Word Y",value:word.dy,format:.number.precision(.fractionLength(3))).monospacedDigit()
            }
            Text("Drag the word in the preview, or nudge with the arrow keys.").font(.caption).foregroundStyle(.secondary)
            Button("Rebuild stack layout"){model.stack(hero:model.selected.layers.firstIndex(where:\.main))}
        } else {
            SectionLabel("Position")
            HStack(alignment:.top,spacing:12) {
                Grid(horizontalSpacing:3,verticalSpacing:3) {
                    ForEach(0..<3) { r in
                        GridRow {
                            ForEach(0..<3) { c in
                                let x=[0.1,0.5,0.9][c],y=[0.1,0.5,0.9][r]
                                let on=abs(model.selected.x-x)<0.001 && abs(model.selected.y-y)<0.001
                                Button {model.selected.x=x; model.selected.y=y} label:{
                                    RoundedRectangle(cornerRadius:2)
                                        .fill(on ? Color.steel : Color.white.opacity(0.18))
                                        .frame(width:18,height:12)
                                }.buttonStyle(.plain).help("Snap to this area of the frame")
                                    .accessibilityLabel("Place at row \(r+1), column \(c+1)")
                            }
                        }
                    }
                }
                VStack(alignment:.leading,spacing:6) {
                    position("X",\.x,model.context?.width ?? 1920)
                    position("Y",\.y,model.context?.height ?? 1080)
                    Picker("Units",selection:$model.pixels) {
                        Text("%").tag(false);Text("px").tag(true)
                    }.pickerStyle(.segmented).labelsHidden().frame(width:80)
                }
            }
            Text("Drag in the preview. Hold ⌥ to skip snapping. Arrow keys nudge 1 px, ⇧ for 10.")
                .font(.caption).foregroundStyle(.secondary)
        }
    }

    // MARK: Motion
    var entrance:Binding<Stage> {
        Binding(get:{model.resolved(model.selected).entrance},set:{ stage in
            let previous=model.resolved(model.selected).entrance
            if previous.angle != stage.angle || previous.kind != stage.kind {model.selected.followPrevious=false}
            model.selected.entrance=stage
        })
    }
    @ViewBuilder var motionTab:some View {
        if model.editingWord {
            let word=model.wordBinding(model.wordIndex)
            SectionLabel("Timing")
            Row("Appears") {
                Stepper(value:word.onset,in:0...max(0,model.selected.exit.first-1)) {
                    Text("frame \(word.wrappedValue.onset)").monospacedDigit()
                }
            }
            SectionLabel("Entrance")
            Toggle("Own entrance for this word",isOn:Binding(get:{word.wrappedValue.motion != nil},set:{on in
                var stage=model.resolved(model.selected).entrance
                stage.last=max(1,stage.last-stage.first);stage.first=0
                word.wrappedValue.motion=on ? stage:nil
            }))
            if let prior=word.wrappedValue.motion {
                StageBasics(stage:Binding<Stage>(get:{word.wrappedValue.motion ?? prior},set:{value in
                    var edited=value;edited.first=0;word.wrappedValue.motion=edited
                }),entering:true,limit:max(1,model.selected.exit.first-word.wrappedValue.onset))
            } else {
                Text("Uses the title's entrance. Every word leaves with the title.").font(.caption).foregroundStyle(.secondary)
            }
        } else {
            SectionLabel("On screen")
            HStack {NumberBox("In",title.start);NumberBox("Out",title.stop)}.lineLimit(1)
            HStack {
                Text("\(model.selected.duration) frames").foregroundStyle(.secondary).monospacedDigit()
                Spacer()
                Button("Timecode…"){precise=true}.sheet(isPresented:$precise){TimingSheet(model:model)}
            }
            if !model.selected.valid {
                Text("Check the title length and motion ranges.").foregroundStyle(Color.amberInk)
                Button("Fit motion to length"){model.selected.fit(model.selected.duration)}.disabled(model.selected.duration<4)
            }
            SectionLabel("Entrance")
            Toggle("Continue from previous title",isOn:Binding(get:{model.selected.follows},set:{model.selected.followPrevious=$0}))
                .help("Enter in the direction the previous title left")
            if model.resolved(model.selected).entrance != model.selected.entrance {
                Text("Following previous exit · \(DirectionPad.name(model.resolved(model.selected).entrance.angle))")
                    .font(.caption).foregroundStyle(Color.steel)
            }
            StageBasics(stage:entrance,entering:true,limit:max(1,model.selected.exit.first-model.selected.entrance.first))
            SectionLabel("Exit")
            StageBasics(stage:title.exit,entering:false,limit:max(1,model.selected.duration-1-model.selected.exit.first))
            if model.selected.exit.travels {
                Button("Point exit at next title"){model.guideNext()}
                    .help("Aim the exit toward the next included title so the eye follows")
            }
            DisclosureGroup("Transition to next title") {
                TransitionControls(model:model).padding(.top,4)
            }
            DisclosureGroup("Advanced",isExpanded:$advanced) {
                VStack(alignment:.leading,spacing:12) {
                    StageExact(stage:entrance,label:"Entrance frames")
                    StageExact(stage:title.exit,label:"Exit frames")
                    Button("Fit motion to length"){model.selected.fit(model.selected.duration)}
                        .disabled(model.selected.duration<4)
                    Picker("Render quality",selection:Binding(get:{model.selected.profile},set:{value in
                        if model.selected.profile != value {
                            model.selected.quality=value;model.selected.approved=false
                            model.status="Render quality changed · include the title again"
                        }
                    })) {
                        ForEach(["Performance","Balanced","Cinematic"],id:\.self){Text($0).tag($0)}
                    }
                    if model.selected.profile=="Performance" {
                        Text("Single layer only. Use Balanced for stacks.").font(.caption).foregroundStyle(Color.amberInk)
                    } else if model.selected.profile=="Cinematic" {
                        Text("Adds motion blur in Resolve. The preview omits blur.").font(.caption).foregroundStyle(.secondary)
                    }
                    if !model.compact { KeyEditor(model:model).id(model.selected.id) }
                }.padding(.top,6)
            }
        }
    }

    var body:some View {
        VStack(alignment:.leading,spacing:0) {
            header.padding(14)
            Divider()
            ScrollView {
                VStack(alignment:.leading,spacing:10) {
                    switch model.inspectorTab {
                    case "Layout": layoutTab
                    case "Motion": motionTab
                    default: textTab
                    }
                }.padding(14).frame(maxWidth:.infinity,alignment:.leading)
            }.clipped()
        }.background(Color.surface)
    }
}

struct SwatchButton:View {
    let rgb:[Double]
    let name:String
    let on:Bool
    let action:()->Void
    var body:some View {
        Button(action:action) {
            Circle().fill(TypeStyle(color:rgb).tint).frame(width:20,height:20)
                .overlay(Circle().strokeBorder(Color.white.opacity(0.25),lineWidth:1))
                .padding(2)
                .overlay(Circle().strokeBorder(on ? Color.steel:.clear,lineWidth:2))
        }.buttonStyle(.plain).help(name).accessibilityLabel("Big word \(name)")
            .accessibilityAddTraits(on ? .isSelected:[])
    }
}

/// Opens the system colour panel and reports picks to one callback at a time.
final class ColorPanel:NSObject {
    static let shared=ColorPanel()
    private var onChange:(([Double])->Void)?
    func edit(_ rgb:[Double],_ change:@escaping ([Double])->Void) {
        onChange=change
        let panel=NSColorPanel.shared
        panel.showsAlpha=false
        panel.color=NSColor(srgbRed:rgb[0],green:rgb[1],blue:rgb[2],alpha:1)
        panel.setTarget(self);panel.setAction(#selector(changed(_:)))
        panel.isContinuous=true
        panel.orderFront(nil)
    }
    @objc func changed(_ panel:NSColorPanel) {
        guard let c=panel.color.usingColorSpace(.sRGB) else {return}
        onChange?([c.redComponent,c.greenComponent,c.blueComponent])
    }
}
