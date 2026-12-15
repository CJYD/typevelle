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
    static let looks=["stack","line","column","cascade"]
    static func name(_ look:String)->String {["stack":"Stack","line":"Line","column":"Column","cascade":"Cascade"][look] ?? "Stack"}
    /// Line height in normalised frame height for text of a given size.
    static func lineHeight(_ size:Double,_ aspect:Double)->Double {0.452*size*aspect}
    static func build(_ d:Draft, hero:Int, aspect:Double, offsets:[Int], look:String) -> [WordLayer] {
        guard look != "stack" else {return build(d,hero:hero,aspect:aspect,offsets:offsets)}
        let tokens=d.text.split(whereSeparator:{$0.isWhitespace}).map { s -> String in
            let clean=s.trimmingCharacters(in:CharacterSet(charactersIn:",.!?;:"))
            return clean.isEmpty ? String(s) : clean.uppercased()
        }
        guard tokens.indices.contains(hero),tokens.count<=12 else {return []}
        let font=NSFont(name:"AvenirNext-Heavy",size:1000) ?? NSFont.systemFont(ofSize:1000,weight:.heavy)
        let widths=tokens.map { ($0 as NSString).size(withAttributes:[.font:font]).width/1000*0.59 }
        let gap=0.17
        var sizes=Array(repeating:0.0,count:tokens.count)
        var lines=[[Int]]()
        if look=="line" {
            // One line, big word twice the size of the others.
            let units=tokens.indices.reduce(0.0){$0+widths[$1]*($1==hero ? 2:1)}+gap*Double(tokens.count-1)
            let small=min(0.195/aspect*1.25*0.5,0.74/units)
            for i in tokens.indices {sizes[i]=i==hero ? small*2:small}
            lines=[Array(tokens.indices)]
        } else {
            // Column and Cascade: the big word on its own line; the other words
            // packed into lines no wider than it, keeping reading order.
            let target=min(0.62,0.235*sqrt(1.778/aspect))
            let big=min(0.195/aspect*1.25,target/max(0.1,widths[hero]))
            let bigWidth=widths[hero]*big
            let widest=tokens.indices.filter{$0 != hero}.map{widths[$0]}.max() ?? 0
            let small=min(big*0.47,bigWidth/max(0.1,widest))
            for i in tokens.indices {sizes[i]=i==hero ? big:small}
            var current=[Int](),used=0.0
            for i in tokens.indices {
                if i==hero {
                    if !current.isEmpty {lines.append(current);current=[];used=0}
                    lines.append([i]);continue
                }
                let w=widths[i]*small
                if !current.isEmpty && used+gap*small+w>bigWidth*1.02 {lines.append(current);current=[];used=0}
                used+=(current.isEmpty ? 0:gap*small)+w;current.append(i)
            }
            if !current.isEmpty {lines.append(current)}
        }
        // Keep tall blocks inside the frame.
        func height()->Double {
            lines.reduce(0.0){$0+lineHeight($1.map{sizes[$0]}.max() ?? 0,aspect)}+0.006*Double(max(0,lines.count-1))
        }
        if height()>0.62 {let k=0.62/height();sizes=sizes.map{$0*k}}
        let lineWidths=lines.map { line in line.reduce(0.0){$0+widths[$1]*sizes[$1]}+gap*Double(line.count-1)*(line.map{sizes[$0]}.min() ?? 0) }
        let step=look=="cascade" ? (lineWidths.max() ?? 0)*0.2 : 0
        let block=zip(lineWidths,lines.indices).map{$0+step*Double($1)}.max() ?? 0
        var result=tokens.enumerated().map { i,token in
            WordLayer(text:token,dx:0,dy:0,onset:offsets.indices.contains(i) ? offsets[i] : 0,
                      style:TypeStyle(font:"Avenir Next",face:"Heavy",size:sizes[i]),main:i==hero)
        }
        var top = -height()/2
        for (n,line) in lines.enumerated() {
            let tallest=line.map{sizes[$0]}.max() ?? 0
            let h=lineHeight(tallest,aspect)
            let space=gap*(line.map{sizes[$0]}.min() ?? 0)
            var x=look=="line" ? -lineWidths[n]/2 : -block/2+step*Double(n)
            for i in line {
                let w=widths[i]*sizes[i]
                result[i].dx=x+w/2
                // Line up baselines: smaller words sit lower in a mixed-size line.
                result[i].dy=top+h/2+0.5*(h-lineHeight(sizes[i],aspect))*0.72
                x+=w+space
            }
            top+=h+0.006
        }
        return result
    }
    /// Approximate extent of a word layout around the title position.
    static func bounds(_ rows:[WordLayer],aspect:Double)->(minX:Double,maxX:Double,minY:Double,maxY:Double) {
        let font=NSFont(name:"AvenirNext-Heavy",size:1000) ?? NSFont.systemFont(ofSize:1000,weight:.heavy)
        var b=(minX:0.0,maxX:0.0,minY:0.0,maxY:0.0)
        for r in rows {
            let w=(r.text as NSString).size(withAttributes:[.font:font]).width/1000*0.59*r.style.size*r.style.tracking
            let h=lineHeight(r.style.size,aspect)
            b.minX=min(b.minX,r.dx-w/2);b.maxX=max(b.maxX,r.dx+w/2)
            b.minY=min(b.minY,r.dy-h/2);b.maxY=max(b.maxY,r.dy+h/2)
        }
        return b
    }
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
    func stack(hero:Int?=nil,look:String?=nil) {
        let tokens=selected.text.split(whereSeparator:{$0.isWhitespace})
        guard tokens.count>0 && tokens.count<=12,selected.duration>=6 else {
            status="Choose 1–12 words and at least six frames.";return
        }
        // Big word: a priority term, then a number, then the longest word.
        let bare=tokens.map{$0.lowercased().trimmingCharacters(in:.punctuationCharacters)}
        let terms=Set(editorial.terms.lowercased().split(separator:",").map{$0.trimmingCharacters(in:.whitespaces)}.filter{!$0.isEmpty})
        let focus=hero ?? bare.firstIndex(where:terms.contains) ?? bare.firstIndex(where:{$0.contains(where:\.isNumber)})
            ?? tokens.indices.max(by:{tokens[$0].count<tokens[$1].count}) ?? 0
        var d=selected
        d.recoverTiming(from:context?.cues ?? [])
        let timing=d.onsets ?? []
        let synced=timing.count==tokens.count && d.precision=="word" && d.original==d.text.replacingOccurrences(of:"\n",with:" ")
        let offsets=synced ? timing : Array(repeating:0,count:tokens.count)
        let last=offsets.max() ?? 0
        guard last+2<d.duration else {status="Extend the clip so its final word can enter.";return}
        if d.words==nil {
            d.entrance=Stage(kind:"drift",first:0,last:min(5,d.duration-3),angle:90,distance:0.045,curve:"exponential")
            d.exit=Stage(kind:"drift",first:max(last+1,d.entrance.last,d.duration-7),last:d.duration-1,angle:90,distance:0.105,curve:"in-exponential")
        }
        let style=look ?? d.look ?? "stack"
        d.look=style
        var rows=WordLayout.build(d,hero:focus,aspect:context?.aspect ?? 16/9.0,offsets:offsets,look:style)
        if rows.count==d.layers.count {
            for i in rows.indices {
                let old=d.layers[i]
                rows[i].accent=old.accent;rows[i].motion=old.motion;rows[i].id=old.id;rows[i].onset=old.onset;rows[i].text=old.text
                let size=rows[i].style.size;rows[i].style=old.style;rows[i].style.size=size
            }
        }
        // Keep the whole layout inside the title-safe area.
        let b=WordLayout.bounds(rows,aspect:context?.aspect ?? 16/9.0)
        let lo=Studio.safeInset,hi=1-Studio.safeInset
        if b.maxX-b.minX<hi-lo {d.x=min(hi-b.maxX,max(lo-b.minX,d.x))}
        if b.maxY-b.minY<hi-lo {d.y=min(hi-b.maxY,max(lo-b.minY,d.y))}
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
        d.entrance=Stage(kind:"drift",first:0,last:6,angle:90,distance:0.035,curve:"exponential")
        guard !d.layers.isEmpty,d.valid else {status="Extend the title before applying this layout.";return}
        selected=d;wordIndex=0;frame=d.exit.first-1;status="Edit each element below"
    }
}
