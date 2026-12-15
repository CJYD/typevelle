import SwiftUI

struct WordLayer:Codable,Identifiable,Equatable {
    var id=UUID()
    var text:String
    var dx,dy:Double
    var onset:Int
    var style:TypeStyle
    var main:Bool
    var motion:Stage?
    var accent:Accent?
}
extension Draft {
    mutating func recoverTiming(from cues:[Cue]) {
        guard onsets==nil,precision=="word",!original.isEmpty,original==text,
              let first=cues.firstIndex(where:{$0.start==start && $0.precision=="word"}) else {return}
        let count=text.split(whereSeparator:{$0.isWhitespace}).count
        let span=Array(cues.dropFirst(first).prefix(count))
        guard span.count==count,span.allSatisfy({$0.group==span[0].group && $0.precision=="word"}),
              span.map(\.text).joined(separator:" ")==original else {return}
        onsets=span.map{$0.start-start}
        if layers.count==count && layers.allSatisfy({$0.onset==0}) && span.last!.start-start<exit.first {
            for i in span.indices {words?[i].onset=span[i].start-start}
        }
    }
    var follows:Bool { followPrevious ?? true }
    var layers:[WordLayer] { words ?? [] }
    var stackValid:Bool {
        layers.count<=12 && layers.allSatisfy {
            !$0.text.trimmingCharacters(in:.whitespacesAndNewlines).isEmpty &&
            (0...1).contains(x+$0.dx) && (0...1).contains(y+$0.dy) &&
            ($0.accent?.valid(duration) ?? true) && ($0.motion.map{$0.safe && $0.first==0} ?? true) && $0.onset>=0 && $0.onset<exit.first && $0.style.safe
        }
    }
    func child(_ word:WordLayer,frame:Int = -1)->Draft {
        var d=self; d.words=nil; d.text=word.text; d.style=word.style
        if let a=word.accent,frame>=a.first && frame<a.last {d.style.color=a.color}
        d.x+=word.dx;d.y+=word.dy
        let stage=word.motion ?? entrance
        d.entrance=stage
        d.entrance.first=max(stage.first,word.onset)
        d.entrance.last=min(exit.first,d.entrance.first+stage.last-stage.first)
        if word.onset>0 && ["none","slide"].contains(stage.kind) {
            d.entrance.kind=stage.kind=="slide" ? "drift":"fade"
        }
        return d
    }
    func matching(_ previous:Draft?) -> Draft {
        guard follows,let out=previous?.exit,["drift","slide"].contains(out.kind),out.distance>0 else {return self}
        var result=self
        if !["drift","slide"].contains(entrance.kind) {result.entrance.kind="drift"}
        result.entrance.angle=out.angle
        return result
    }
}
struct WordLayout {
    static func build(_ d:Draft, hero:Int, aspect:Double, offsets:[Int]) -> [WordLayer] {
        let tokens=d.text.split(whereSeparator:{$0.isWhitespace}).map { s -> String in
            let clean=s.trimmingCharacters(in:CharacterSet(charactersIn:",.!?;:"))
            return clean.isEmpty ? String(s) : clean.uppercased()
        }
        guard tokens.indices.contains(hero),tokens.count<=12 else {return []}
        let font=NSFont(name:"AvenirNext-Heavy",size:1000) ?? NSFont.systemFont(ofSize:1000,weight:.heavy)
        let widths=tokens.map { ($0 as NSString).size(withAttributes:[.font:font]).width/1000*0.59 }
        let target=min(0.68,0.235*sqrt(1.778/aspect))
        let heroSize=min(0.195/aspect*1.25,target/max(0.1,widths[hero]))
        let mainWidth=widths[hero]*heroSize
        var result=tokens.enumerated().map { i,token in
            WordLayer(text:token,dx:0,dy:0,onset:offsets.indices.contains(i) ? offsets[i] : 0,
                      style:TypeStyle(font:"Avenir Next",face:"Heavy",size:heroSize), main:i==hero)
        }
        for before in [true,false] {
            let row=before ? Array(0..<hero) : Array((hero+1)..<tokens.count)
            if row.isEmpty {continue}
            let units=row.reduce(0.0){$0+widths[$1]}+0.17*Double(row.count-1)
            let size=min(heroSize*0.47,target/units)
            var left=before ? -mainWidth/2 : mainWidth/2-units*size
            for i in row {
                result[i].style.size=size
                result[i].dx=left+widths[i]*size/2
                result[i].dy=(before ? -1.0:1.0)*(0.226*(heroSize+size)+0.002)*aspect
                left+=(widths[i]+0.17)*size
            }
        }
        return result
    }
}
extension Studio {
    func resolved(_ d:Draft)->Draft {
        let prev=drafts.filter{$0.approved && $0.start<d.start}.max{$0.start<$1.start}
        return d.matching(prev)
    }
    func stack(hero:Int?=nil) {
        let tokens=selected.text.split(whereSeparator:{$0.isWhitespace})
        guard tokens.count>0 && tokens.count<=12,selected.duration>=6 else {
            status="Choose 1–12 words and at least six frames.";return
        }
        let focus=hero ?? tokens.indices.max(by:{tokens[$0].count<tokens[$1].count}) ?? 0
        var d=selected
        d.recoverTiming(from:context?.cues ?? [])
        let timing=d.onsets ?? []
        let synced=timing.count==tokens.count && d.precision=="word" && d.original==d.text.replacingOccurrences(of:"\n",with:" ")
        let offsets=synced ? timing : Array(repeating:0,count:tokens.count)
        let last=offsets.max() ?? 0
        guard last+2<d.duration else {status="Extend the clip so its final word can enter.";return}
        if d.words==nil {
            d.entrance=Stage(kind:"drift",first:0,last:min(5,d.duration-3),angle:90,distance:0.045,curve:"cubic")
            d.exit=Stage(kind:"drift",first:max(last+1,d.entrance.last,d.duration-7),last:d.duration-1,angle:90,distance:0.105,curve:"in")
        }
        var rows=WordLayout.build(d,hero:focus,aspect:context?.aspect ?? 16/9.0,offsets:offsets)
        if rows.count==d.layers.count {
            for i in rows.indices {
                let old=d.layers[i]
                rows[i].accent=old.accent;rows[i].motion=old.motion;rows[i].id=old.id;rows[i].onset=old.onset;rows[i].text=old.text
                let size=rows[i].style.size;rows[i].style=old.style;rows[i].style.size=size
            }
        }
        d.count=nil;d.words=rows
        selected=d;wordIndex=focus;frame=max(d.entrance.last,d.exit.first-1)
        status=synced ? "Word starts follow the source dialogue" : "Shared entrance · set individual starts manually"
    }
    func guideNext() {
        guard let i=drafts.indices.filter({drafts[$0].approved && drafts[$0].start>selected.start})
                .min(by:{drafts[$0].start<drafts[$1].start}) else {status="Include a later title first.";return}
        let dx=(drafts[i].x-selected.x)*(context?.aspect ?? 1)
        let dy=selected.y-drafts[i].y
        guard hypot(dx,dy)>0.001 else {status="Set different resting positions first.";return}
        selected.exit.kind="drift"
        selected.exit.angle=(atan2(dy,dx)*180 / .pi+360).truncatingRemainder(dividingBy:360)
        selected.approved=true
        drafts[i].followPrevious=true
        status="Exit aims at the next title. Its entrance follows."
    }
    func wordBinding(_ i:Int)->Binding<WordLayer> {
        let backup=selected.layers[i]
        return Binding(get:{ self.selected.layers.indices.contains(i) ? self.selected.layers[i]:backup },set:{value in
            guard self.selected.layers.indices.contains(i) else {return}
            self.selected.words?[i]=value
        })
    }
}
struct WordInspector:View {
    @ObservedObject var model:Studio
    var body:some View {
        VStack(alignment:.leading,spacing:8) {
            Menu("Build layout") {
                Button("Active word captions"){model.captionSelection()}
                ForEach(LayoutKind.allCases,id:\.self){layout in Button(layout.rawValue){model.layout(layout)}}
            }.disabled(!model.selected.layers.isEmpty)
            HStack {
                Button("White stack"){model.stack()}.help("Build short all-caps layers. Drag the stack, or Shift-drag the selected word.")
                if !model.selected.layers.isEmpty {
                    Button("Whole title"){model.selected.words=nil}
                }
            }
            if !model.selected.layers.isEmpty {
                ScrollView(.horizontal,showsIndicators:false) {
                    HStack {
                        ForEach(Array(model.selected.layers.enumerated()),id:\.element.id) {i,w in
                            Button(w.text){model.wordIndex=i}.foregroundStyle(i==model.wordIndex ? Color.steel:.primary)
                        }
                    }
                }
                if model.selected.layers.indices.contains(model.wordIndex) {
                    let word=model.wordBinding(model.wordIndex)
                    HStack {
                        TextField("Word",text:word.text)
                        ColorPicker("Word fill",selection:word.style.tint,supportsOpacity:false).labelsHidden()
                        Button("Emphasize"){model.stack(hero:model.wordIndex)}
                    }
                    HStack {
                        Picker("Word font",selection:word.style.font) {
                            ForEach(TypeStyle.families,id:\.self){Text($0).tag($0)}
                        }.labelsHidden().onChange(of:word.wrappedValue.style.font){_,font in
                            if !TypeStyle.faces(font).contains(word.wrappedValue.style.face) {
                                word.wrappedValue.style.face="Regular"
                            }
                        }
                        Picker("Word face",selection:word.style.face) {
                            ForEach(TypeStyle.faces(word.wrappedValue.style.font),id:\.self){Text($0).tag($0)}
                        }.labelsHidden()
                    }
                    HStack {
                        Text("Size");Slider(value:word.style.size,in:0.005...0.42)
                        NumberBox("Start",word.onset)
                    }
                    HStack {
                        Text("Tracking");Slider(value:word.style.tracking,in:0.4...2)
                    }
                    AccentControl(word:word)
                    Toggle("Custom word entrance",isOn:Binding(get:{word.wrappedValue.motion != nil},set:{on in
                        var stage=model.resolved(model.selected).entrance
                        stage.last=max(1,stage.last-stage.first);stage.first=0
                        word.wrappedValue.motion=on ? stage:nil
                    }))
                    if let prior=word.wrappedValue.motion {
                        let motion=Binding<Stage>(get:{word.wrappedValue.motion ?? prior},set:{value in
                            var edited=value;edited.first=0;word.wrappedValue.motion=edited
                        })
                        Picker("Motion",selection:motion.kind) {
                            ForEach(Stage.kinds,id:\.self){Text($0.capitalized).tag($0)}
                        }
                        NumberBox("Frames",motion.last)
                        Picker("Ease",selection:motion.curve) {
                            ForEach(Stage.curves,id:\.self){Text($0).tag($0)}
                        }
                        if ["slide","drift"].contains(prior.kind) {
                            TextField("Angle °",value:motion.angle,format:.number)
                            Slider(value:motion.distance,in:0...0.5)
                        }
                        Text("Ends by the group exit. Turn off to inherit travel.").font(.caption).foregroundStyle(.secondary)
                    }
                    HStack {
                        Text("ΔX");TextField("Word X",value:word.dx,format:.number.precision(.fractionLength(4)))
                        Text("ΔY");TextField("Word Y",value:word.dy,format:.number.precision(.fractionLength(4)))
                    }
                }
            }
        }
    }
}
extension TypeStyle {
    static let families=["Open Sans","Georgia","Helvetica Neue","Avenir Next","Times New Roman","Arial","Menlo"]
    static func faces(_ font:String)->[String] {
        ["Regular","Italic","Bold","Bold Italic"] + (font=="Open Sans" ? ["Semibold","Extrabold"] : font=="Avenir Next" ? ["Heavy","Demi Bold","Medium"] : font=="Helvetica Neue" ? ["Light","Medium","Thin"] : [])
    }
}

enum LayoutKind:String,CaseIterable {
    case letters="Stagger letters", compare="Product comparison", pros="Pros and cons", chapter="Chapter heading", lower="Lower third"
}
extension Studio {
    func layout(_ kind:LayoutKind) {
        var d=selected
        let aspect=context?.aspect ?? 16/9.0
        let letters=kind == .letters
        let fields=letters ? d.text.map(String.init) : d.text.components(separatedBy:"|").map{$0.trimmingCharacters(in:.whitespacesAndNewlines)}
        guard letters ? (1...12).contains(fields.count) : fields.count==2 && fields.allSatisfy({!$0.isEmpty}) else {
            status=letters ? "Use 1–12 characters." : "Separate two labels with | in the title field.";return
        }
        let split=kind == .compare || kind == .pros
        let wide=split && aspect>=1.2
        d.count=nil;d.x=kind == .lower ? 0.26:0.5;d.y=kind == .lower ? 0.79:0.5
        d.words=fields.enumerated().compactMap { i,text in
            if text.trimmingCharacters(in:.whitespacesAndNewlines).isEmpty {return nil}
            var style=d.style
            let direction=i==0 ? -1.0:1.0
            let delay=letters ? i*2:i*5
            let offset:Double, height:Double
            if letters {
                style.font="Menlo";style.face="Bold";style.size=min(0.13,1.85/Double(fields.count))
                offset=(Double(i)-Double(fields.count-1)/2)*style.size*0.36
                height=0
            } else {
                let major=kind == .chapter ? i==1:i==0
                style.font="Avenir Next";style.face=major || split ? "Heavy":"Medium"
                style.size=min(split ? 0.065:major ? 0.075:0.042,0.78/Double(max(1,text.count)))
                if kind == .pros {style.color=i==0 ? [0.6,0.88,0.73]:[1,0.68,0.52]}
                offset=wide ? direction*0.23:0
                height=wide ? 0:direction*(split ? 0.09:0.022*aspect)
            }
            return WordLayer(text:text,dx:offset,dy:height,onset:delay,style:style,main:i==0)
        }
        d.entrance=Stage(kind:"drift",first:0,last:6,angle:90,distance:0.035,curve:"cubic")
        guard !d.layers.isEmpty,d.valid else {status="Extend the title before applying this layout.";return}
        selected=d;wordIndex=0;frame=d.exit.first-1;status="Edit each element below"
    }
}
