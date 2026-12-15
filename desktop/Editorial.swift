import Foundation

struct Editorial: Codable {
    static let modes = ["Minimal","Cinematic","Product Review","Kinetic","Captions","Educational","Manual"]
    var mode = "Cinematic"
    var density = 5
    var gap = 0.5
    var maxWords = 7
    var terms = ""
    var lines:Int?
    var highlight:Bool?
    var lower,upper,minimum,maximum:Int?
    var intensity:Double?
    var limitsValid:Bool {
        let lo=minimum ?? 4,hi=maximum ?? 36000
        return (4...36000).contains(lo) && (lo...36000).contains(hi) &&
          (lower ?? 0)<(upper ?? 100000000) && (0...2).contains(intensity ?? 1)
    }
    func wrapped(_ tokens:[String])->String {
        let count=min(tokens.count,max(1,min(4,lines ?? 1)))
        guard count>1 else {return tokens.joined(separator:" ")}
        return (0..<count).map { i in
            let a=i*tokens.count/count,b=(i+1)*tokens.count/count
            return tokens[a..<b].joined(separator:" ")
        }.joined(separator:"\n")
    }
    func phrases(_ cues:[Cue],fps:Double) -> [[Cue]] {
        var result=[[Cue]](), group=[Cue]()
        for cue in cues {
            if let last=group.last, group.count >= (mode=="Captions" && highlight==true ? min(12,maxWords):maxWords) ||
                cue.stop-(group.first?.start ?? cue.start) > (maximum ?? 36000) || last.group != cue.group ||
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
        guard mode != "Manual", limitsValid, fps>0 else {return []}
        let end=min(end,upper ?? end)
        let cues=cues.filter{$0.start >= (lower ?? 0) && $0.stop<=end}
        guard !cues.isEmpty else {return []}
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
            let length=min(end-q.start,max(minimum ?? 4,last.stop-first.start))
            guard length>=(minimum ?? 4),length<=(maximum ?? 36000) else {continue}
            q.fit(length)
            q.sourceCues=chunk;q.ruleScore=score-30*repeatCount
            q.onsets=chunk.map{$0.start-first.start}
            q.entrance.distance *= intensity ?? 1;q.exit.distance *= intensity ?? 1
            q.original=text;q.text=wrapped(chunk.map(\.text));q.reason=reason;q.precision=first.precision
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
    func manualRange() {
        guard let c=context else {return}
        let lo=editorial.lower ?? c.start,hi=editorial.upper ?? c.stop
        let cues=c.cues.filter{$0.start>=lo && $0.stop<=hi}
        guard let a=cues.first,let b=cues.last,b.stop-a.start>=4,b.stop-a.start<=36000 else {
            status="Select complete cues over 4–36000 frames.";return
        }
        var d=Draft();d.start=a.start;d.fit(b.stop-a.start)
        d.original=cues.map(\.text).joined(separator:" ");d.text=editorial.wrapped(cues.map(\.text))
        d.sourceCues=cues;d.onsets=cues.map{$0.start-a.start}
        d.precision=cues.allSatisfy{$0.precision=="word"} ? "word":"segment"
        d.reason="Selected range";d.approved=false
        guard d.valid else {status="Shorten the selected text.";return}
        drafts.append(d);select(drafts.count-1);status="Review selected dialogue"
    }
    func analyze() {
        guard let c=context else {return}
        guard editorial.limitsValid else {status="Check range and duration limits.";return}
        var proposals=editorial.suggestions(c.cues,fps:c.fps,end:c.stop)
        var fallback=0
        if editorial.mode=="Captions" && editorial.highlight==true {
            for i in proposals.indices {
                if !proposals[i].caption(aspect:c.aspect,lines:editorial.lines ?? 1) {fallback+=1}
            }
        }
        var count=0
        for item in proposals where !drafts.contains(where:{$0.original==item.original && $0.start==item.start}) {
            drafts.append(item);count+=1
        }
        if count>0 { select(drafts.count-count) }
        status=count>0 ? "\(count) suggestions · check Include to approve" : "No new suggestions for this selection"
        if fallback>0 {status+=" · \(fallback) plain captions without usable word timing"}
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

enum BulkEdit:String,CaseIterable {
    case include="Include valid drafts",exclude="Exclude all",type="Copy typography",position="Copy position",motion="Copy motion",quality="Copy render profile"
}
extension Studio {
    var includedCount:Int {drafts.reduce(0){$0+($1.approved ? 1:0)}}
    func batchEdit(_ edit:BulkEdit) {
        let source=selected
        var plan=drafts,changed=0,skipped=0
        for i in plan.indices {
            var d=plan[i]
            if edit == .exclude {d.approved=false}
            else if edit == .include {
                guard d.valid,d.start>=(context?.start ?? 0),d.stop<=(context?.stop ?? Int.max) else {skipped+=1;continue}
                d.approved=true
            } else {
                guard d.approved,i != index else {continue}
                switch edit {
                case .type:
                    guard d.layers.count==source.layers.count else {skipped+=1;continue}
                    d.style=source.style
                    for j in d.layers.indices {d.words?[j].style=source.layers[j].style}
                case .position:d.x=source.x;d.y=source.y
                case .quality:d.quality=source.profile
                case .motion:
                    guard source.valid,d.duration>=4 else {skipped+=1;continue}
                    let ratio=Double(d.duration-1)/Double(source.duration-1)
                    func scale(_ stage:Stage)->Stage {
                        var result=stage
                        result.first=Int((Double(stage.first)*ratio).rounded())
                        result.last=Int((Double(stage.last)*ratio).rounded())
                        return result
                    }
                    d.entrance=scale(source.entrance);d.exit=scale(source.exit)
                    d.keys=source.keys?.map { k in
                        var item=k;item.frame=Int((Double(k.frame)*ratio).rounded());return item
                    }
                default:break
                }
                guard d.valid else {skipped+=1;continue}
                if d != plan[i] {d.approved=false}
            }
            if plan[i] != d {plan[i]=d;changed+=1}
        }
        if changed>0 {drafts=plan}
        status="Changed \(changed) · skipped \(skipped). Review inclusion before generating."
    }
    var linkedPlan:[Draft] {
        var plan=drafts.filter(\.approved)
        let order=plan.indices.sorted {plan[$0].start==plan[$1].start ? $0<$1:plan[$0].start<plan[$1].start}
        var previous:Draft?,group:Draft?
        for i in order {
            if group?.start != plan[i].start {previous=group;group=plan[i]}
            plan[i]=plan[i].matching(previous)
        }
        return plan
    }
}
