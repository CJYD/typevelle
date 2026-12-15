import Foundation

extension Studio {
    var studying:Bool { context?.key=="sample" }
    func study() {
        guard !busy else { return }
        saveDrafts()
        playing=false;reference=nil;referenceFrame=nil;index=0;wordIndex=0;wordScope=false;scriptRange=nil
        let labels=["The","light","changes","everything.","Every","frame","tells","a","story."]
        let marks=[23,25,33,47,68,75,84,92,94,106]
        let cues=labels.indices.map { i in
            Cue(text:labels[i],start:marks[i],stop:marks[i+1],provider:"Local study",precision:"word",group:i<4 ? "a":"b")
        }
        context=Context(project:"Offline",name:"White Stack · Local study",token:"sample-v1",key:"sample",
                        width:1920,height:1080,pixel:"square",fps:24000/1001,drop:false,
                        start:0,stop:144,playhead:23,warnings:[],writable:false,tracks:[],cues:cues)
        editorial=Editorial(mode:"Captions")
        var demo=editorial.suggestions(cues,fps:24000/1001,end:144)
        demo[0].x=0.70;demo[0].y=0.33;demo[0].stop=80
        demo[1].x=0.31;demo[1].y=0.66;demo[1].stop=123
        for i in demo.indices {
            demo[i].approved=true
            demo[i].reason="Word stack"
            demo[i].words=WordLayout.build(demo[i],hero:1,aspect:16/9,offsets:demo[i].onsets ?? [])
            demo[i].entrance=Stage(kind:"drift",first:0,last:5,angle:90,distance:0.045,curve:"exponential")
            let last=demo[i].duration-1
            demo[i].exit=Stage(kind:"drift",first:last-11,last:last,angle:i==0 ? 205:90,distance:0.11,curve:"in-exponential")
        }
        demo[0].words?[1].motion=Stage(kind:"pop",first:0,last:8,curve:"back")
        demo[0].words?[2].motion=Stage(kind:"tracking",first:0,last:7,curve:"cubic")
        demo[0].words?[3].motion=Stage(kind:"drift",first:0,last:9,angle:180,distance:0.08,curve:"out")
        drafts=demo;history=History();select(0);wordIndex=1;frame=34;sequence=true
        status="Sample study · drag to move a title, double-click a word to edit it alone"
    }
    var sequenceBounds:ClosedRange<Int> {
        let active=drafts.filter(\.approved)
        let first=active.map(\.start).min() ?? selected.start
        let last=active.map(\.stop).max() ?? selected.stop
        return first...max(first,last-1)
    }
}
