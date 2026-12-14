import Foundation

struct Editorial: Codable {
    static let modes = ["Minimal","Cinematic","Product Review","Kinetic","Captions","Educational","Manual"]
    var mode = "Cinematic"
    var density = 5
    var gap = 0.5
    var maxWords = 7
    var terms = ""
    func phrases(_ cues:[Cue],fps:Double) -> [[Cue]] {
        var result=[[Cue]](), group=[Cue]()
        for cue in cues {
            if let last=group.last, group.count >= maxWords || last.group != cue.group ||
                Double(cue.start-last.stop)>fps*0.45 || cue.precision != "word" ||
                last.text.last.map({".!?,;:".contains($0)}) == true {
                result.append(group);group=[]
            }
            group.append(cue)
        }
        if !group.isEmpty {result.append(group)}
        return result
    }
    func rank(_ text:String, previous:String) -> (Int,String) {
        let lower=text.lowercased()
        let words=lower.split(whereSeparator:{!$0.isLetter && !$0.isNumber}).map(String.init)
        let keyword=terms.lowercased().split(separator:",").map{$0.trimmingCharacters(in:.whitespaces)}
        var score=words.count>=3 && words.count<=8 ? 20 : 5
        var reason="Short phrase"
        if text.last.map({".!?".contains($0)}) == true {score+=10;reason="Complete thought"}
        if words.contains(where:{["light","story","color","quality","focus","image","lens","camera","cinematic"].contains($0)}) {
            score+=15;reason="Filmmaking concept"
        }
        if words.contains(where:{["but","better","versus","unlike","worst","best","problem","downside","advantage","recommend"].contains($0)}) {
            score+=mode=="Product Review" ? 40 : 18;reason="Comparison or opinion"
        }
        if words.contains(where:{["means","first","second","step","because","therefore","remember"].contains($0)}) {
            score+=mode=="Educational" ? 42 : 14;reason="Explanation or takeaway"
        }
        if lower.contains(where:{$0.isNumber}) || lower.contains("$") || lower.contains("%") {
            score+=mode=="Product Review" ? 50 : 22;reason="Number or specification"
        }
        if keyword.contains(where:{!$0.isEmpty && lower.contains($0)}) {score+=60;reason="Your terminology"}
        if previous.lowercased().hasSuffix("?") { score+=8 }
        return (score,reason)
    }
    func suggestions(_ cues:[Cue],fps:Double,end:Int) -> [Draft] {
        guard mode != "Manual", !cues.isEmpty, fps>0 else {return []}
        var candidates=[(Int,Draft)](), seen=[String:Int](), previous=""
        for chunk in phrases(cues,fps:fps) {
            guard let first=chunk.first,let last=chunk.last else {continue}
            let text=chunk.map(\.text).joined(separator:" ")
            let (score,reason)=rank(text,previous:previous)
            previous=text
            let key=text.lowercased().trimmingCharacters(in:.punctuationCharacters)
            let repeatCount=seen[key,default:0]
            seen[key]=repeatCount+1
            var q=Draft()
            q.start=first.start
            let length=min(end-q.start,max(4,last.stop-first.start))
            guard length>=4 else {continue}
            q.fit(length)
            q.onsets=chunk.map{$0.start-first.start}
            q.original=text;q.text=text;q.reason=reason;q.precision=first.precision
            q.approved=false
            q.style.size=min(0.085,1.55/Double(max(1,text.count)))
            if mode=="Captions" {q.y=0.83;q.entrance.kind="fade"}
            if mode=="Kinetic" {q.entrance.kind="pop"}
            candidates.append((score-30*repeatCount,q))
        }
        if mode=="Captions" {return candidates.map{$0.1}}
        var result=[Draft]()
        let span=Double((cues.last?.stop ?? end)-(cues.first?.start ?? 0))/fps
        let limit=max(1,Int(ceil(span*Double(density)/60)))
        let spacing=Int((gap*fps).rounded())
        for (score,q) in candidates.sorted(by:{$0.0==$1.0 ? $0.1.start<$1.1.start : $0.0>$1.0}) {
            if result.count>=limit {break}
            if score>0 && !result.contains(where:{$0.start<q.stop+spacing && $0.stop+spacing>q.start}) {
                result.append(q)
            }
        }
        return result.sorted{$0.start<$1.start}
    }
}

extension Studio {
    func analyze() {
        guard let c=context else {return}
        let proposals=editorial.suggestions(c.cues,fps:c.fps,end:c.stop)
        var count=0
        for item in proposals where !drafts.contains(where:{$0.original==item.original && $0.start==item.start}) {
            drafts.append(item);count+=1
        }
        if count>0 { select(drafts.count-count) }
        status=count>0 ? "\(count) suggestions · check Include to approve" : "No new suggestions for this selection"
    }
    func dissolve() {
        guard let i=drafts.indices.filter({drafts[$0].approved && drafts[$0].start > selected.start})
            .min(by:{drafts[$0].start<drafts[$1].start}) else {
            status="Include a later title to crossfade into.";return
        }
        var left=selected,right=drafts[i]
        let offset=right.start-left.start
        guard offset>=left.entrance.last && overlap>=2 && overlap<=right.exit.first+1 else {
            status="Shorten the overlap or adjust the two motion ranges.";return
        }
        left.stop=right.start+overlap
        left.exit=Stage(kind:"fade",first:offset,last:offset+overlap-1)
        right.entrance=Stage(kind:"fade",first:0,last:overlap-1)
        left.approved=true
        selected=left;drafts[i]=right;frame=offset+overlap/2
        status="Crossfade · \(overlap) frames across two tracks"
    }
}
