import SwiftUI

struct Accent:Codable,Equatable {
    var first,last:Int  // Last is exclusive, matching the source cue.
    var color:[Double]
    func valid(_ duration:Int)->Bool {
        first>=0 && first<last && last<=duration && color.count==3 && color.allSatisfy{(0...1).contains($0)}
    }
}
extension Draft {
    mutating func caption(aspect:Double,lines:Int) -> Bool {
        guard let cues=sourceCues,precision=="word",!cues.isEmpty,cues.count<=12,
              cues.allSatisfy({$0.precision=="word" && $0.start>=start && $0.stop<=stop}),
              zip(cues,cues.dropFirst()).allSatisfy({$0.stop<=$1.start}),
              original==text.replacingOccurrences(of:"\n",with:" "),words==nil,profile != "Performance" || cues.count==1 else {return false}
        let font=NSFont(name:"AvenirNext-DemiBold",size:1000) ?? NSFont.systemFont(ofSize:1000)
        let widths=cues.map { ($0.text as NSString).size(withAttributes:[.font:font]).width/1000*0.59 }
        let rows=min(cues.count,max(1,min(4,lines)))
        var parts=[[Int]]()
        var begin=0
        for i in 0..<rows {
            let target=widths[begin...].reduce(0,+)/Double(rows-i)
            var end=begin+1,total=widths[begin]
            while end<cues.count-(rows-i-1) && (i==rows-1 || total+widths[end]*0.5<=target) {
                total+=widths[end];end+=1
            }
            parts.append(Array(begin..<end));begin=end
        }
        let spans=parts.map{row in row.reduce(0.0){$0+widths[$1]}+Double(row.count-1)*0.18}
        let size=min(0.085/aspect,0.78/max(0.01,spans.max() ?? 1))
        guard size>=0.005 else {return false}
        var result=[WordLayer]()
        for (i,row) in parts.enumerated() {
            var x = -spans[i]*size/2
            for j in row {
                let cue=cues[j]
                let mark=Accent(first:cue.start-start,last:cue.stop-start,color:[1,0.76,0.29])
                result.append(WordLayer(text:cue.text,dx:x+widths[j]*size/2,
                    dy:(Double(i)-Double(rows-1)/2)*size*aspect*0.72,onset:0,
                    style:TypeStyle(font:"Avenir Next",face:"Demi Bold",size:size),main:false,accent:mark))
                x+=(widths[j]+0.18)*size
            }
        }
        var candidate=self
        candidate.words=result;candidate.x=0.5;candidate.y=0.8
        candidate.entrance.kind="none";candidate.exit.kind="none";candidate.followPrevious=false
        guard candidate.valid else {return false}
        self=candidate;return true
    }
}
extension Studio {
    func captionSelection() {
        var d=selected
        guard d.caption(aspect:context?.aspect ?? 16/9,lines:editorial.lines ?? 1) else {
            status="Use 1–12 original, non-overlapping word cues inside the title range.";return
        }
        selected=d;wordIndex=0;frame=d.layers.first?.accent?.first ?? 0
        status="Speech highlights · adjust the accent for each word"
    }
}
struct AccentControl:View {
    @Binding var word:WordLayer
    var body:some View {
        if let mark=word.accent {
            HStack {
                ColorPicker("Spoken color",selection:Binding(get:{
                    TypeStyle(color:mark.color).tint
                },set:{color in var s=TypeStyle();s.tint=color;word.accent?.color=s.color}),supportsOpacity:false)
                Text("\(mark.first)–\(mark.last-1)").monospacedDigit()
                Button("Clear"){word.accent=nil}
            }
        }
    }
}
