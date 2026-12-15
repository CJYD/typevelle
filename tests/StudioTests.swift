import Foundation
@main struct StudioTests {
    @MainActor static func main() throws {
        if CommandLine.arguments.contains("--lab-plan") {
            let c=try JSONDecoder().decode(Context.self,from:FileHandle.standardInput.readDataToEndOfFile())
            precondition(c.writable && c.cues.count==15)
            let model=Studio();model.study()
            for i in 0..<2 {
                model.drafts[i].start+=c.start;model.drafts[i].stop+=c.start
                let cues=Array(c.cues[i==0 ? 0..<4:4..<9])
                model.drafts[i].sourceCues=cues
                model.drafts[i].original=cues.map(\.text).joined(separator:" ")
            }
            model.drafts[0].words?[1].style.outline=0.014
            model.drafts[0].words?[1].style.hollow=true
            model.drafts[1].stop=c.start+112
            model.drafts[1].exit=Stage(kind:"fade",first:38,last:43)
            var engine=Editorial(mode:"Captions")
            engine.lines=2;engine.lower=c.start+112
            var tail=engine.suggestions(c.cues,fps:c.fps,end:c.stop)[0]
            precondition(tail.caption(aspect:c.aspect,lines:2))
            tail.approved=true;model.drafts.append(tail)
            var endCard=Draft(text:"typevelle.",start:c.start+163,stop:c.start+228)
            endCard.fit(65)
            endCard.style=TypeStyle(font:"Avenir Next",face:"Heavy",size:0.106)
            endCard.keys=[MotionKey(channel:"End",frame:0,value:0,curve:"linear"),MotionKey(channel:"End",frame:16,value:1,curve:"cubic")]
            model.drafts.append(endCard)
            let plan=Plan(c,model.approved)
            precondition(plan.entries.allSatisfy(\.available) && plan.lanes==2)
            FileHandle.standardOutput.write(try plan.data())
            return
        }
        let engine=Editorial(mode:"Product Review",density:6,gap:0.25,maxWords:7)
        let cues=(0..<1500).map { i in
            Cue(text:["The","new","sensor","supports","4K."][i%5],start:i*10,stop:i*10+10,provider:"resolve-native",precision:"word",group:"a")
        }
        let start=Date()
        let ranked=engine.suggestions(cues,fps:25,end:15000)
        print("600 s analysis",Date().timeIntervalSince(start),"s")
        precondition(!ranked.isEmpty && ranked.count<=60 && ranked.first!.text=="The new sensor supports 4K.")
        precondition(engine.rank("120 fps",previous:"").0 > engine.rank("Looks very nice",previous:"").0)
        var captions=engine; captions.mode="Captions"
        precondition(captions.suggestions(cues,fps:25,end:15000).count==300)
        var cap=captions.suggestions(Array(cues.prefix(5)),fps:25,end:50)[0]
        var invalidCaption=cap
        invalidCaption.sourceCues?[0].stop=15
        precondition(!invalidCaption.caption(aspect:16/9,lines:2))
        precondition(cap.caption(aspect:16/9,lines:2) && cap.layers.count==5)
        precondition(Set(cap.layers.map(\.dy)).count==2)
        for f in 0..<50 {
            let active=cap.layers.filter{cap.child($0,frame:f).style.color != $0.style.color}
            precondition(active.count==1 && active[0].id==cap.layers[f/10].id)
        }
        if CommandLine.arguments.contains("--captions") {
            print(String(decoding:try JSONEncoder().encode(cap),as:UTF8.self))
        }
        let model=Studio()
        var a=Draft(),b=Draft();a.start=0;b.start=60;b.stop=156;model.drafts=[a,b]
        model.dissolve()
        precondition(model.selected.stop==72 && model.drafts[1].entrance.last==11)
        for f in 0...11 {
            let left=Pose(model.selected,60+f,16/9)
            let right=Pose(model.drafts[1],f,16/9)
            precondition(abs(left.opacity+right.opacity-1)<0.000001)
        }
        var target=b;target.x=0.72;target.y=0.76
        var fixturesPairs=[[Draft]]()
        for kind in Handoff.allCases {
            let (x,y)=kind.pair(a,target,length:12,delay:0,aspect:16/9)!
            precondition(x.nextTitle==y.id && x.handoff==kind && y.x==target.x && x.y==a.y)
            if kind == .match {
                let start=Pose(y,0,16/9),end=Pose(x,x.exit.last,16/9)
                precondition(abs(start.x-a.x)<0.00001 && abs(start.y-a.y)<0.00001)
                precondition(abs(end.x-y.x)<0.00001 && abs(end.y-y.y)<0.00001)
            }
            let lanes=Plan(nil,[x,y]).lanes
            precondition(lanes==((kind == .cut || kind == .fade) ? 1:2))
            fixturesPairs.append([x,y])
        }
        if CommandLine.arguments.contains("--pairs") {
            print(String(decoding:try JSONEncoder().encode(fixturesPairs),as:UTF8.self))
        }
        precondition(Handoff.travel.pair(a,target,length:99,delay:0,aspect:1)==nil)
        let p=Preset(name:"test",style:a.style,entrance:a.entrance,exit:a.exit,x:0.5,y:0.2,duration:96)
        let old=try JSONEncoder().encode(Library(schema:1,items:[p]))
        let migrated=try Store.library(old)
        precondition(migrated[0].y==0.8)
        var invalid=p;invalid.style.color=[]
        let corrupt=try JSONEncoder().encode(Library(items:[invalid]))
        precondition((try? Store.library(corrupt))==nil)
        a.exit=Stage(kind:"drift",first:80,last:95,angle:225)
        b.entrance.angle=0
        precondition(b.matching(a).entrance.angle==225)
        b.followPrevious=false
        precondition(b.matching(a).entrance.angle==0)
        a.text="The light changes everything"
        let rows=WordLayout.build(a,hero:1,aspect:16/9,offsets:[0,2,10,24])
        precondition(rows.count==4 && rows[1].main && rows[1].style.size>rows[0].style.size)
        precondition(rows[2].dx<rows[3].dx && rows[3].onset==24)
        if CommandLine.arguments.contains("--fixture") {
            a.start=86423;a.stop=86480;a.x=0.28;a.y=0.35;a.words=rows
            a.entrance=Stage(kind:"drift",first:0,last:5,angle:0,distance:0.04,curve:"cubic")
            a.exit=Stage(kind:"drift",first:45,last:56,angle:315,distance:0.11,curve:"in")
            b.text="Every frame tells a story";b.x=0.72;b.y=0.65;b.start=86468;b.stop=86523
            b.entrance=Stage(kind:"drift",first:0,last:5);b.followPrevious=true
            b.exit=Stage(kind:"drift",first:43,last:54,angle:90,distance:0.11,curve:"in")
            b.words=WordLayout.build(b,hero:1,aspect:16/9,offsets:[0,7,16,24,26])
            print(String(decoding:try JSONEncoder().encode([a,b.matching(a)]),as:UTF8.self))
        }
        model.study()
        precondition(model.studying && model.approved.count==2 && model.approved.allSatisfy(\.valid))
        precondition(model.approved[1].entrance.angle==205 && model.sequenceBounds==23...122)
        precondition(Preset.originals.count==8 && Preset.originals.allSatisfy(\.safe))
        var keyed=model.approved[0]
        keyed.keys=[MotionKey(channel:"X",frame:0,value:0,curve:"linear"),
                    MotionKey(channel:"X",frame:10,value:0.1,curve:"linear")]
        precondition(keyed.keysValid && abs(keyed.sample("X",5)-0.05)<0.00001)
        keyed.words?[1].motion=Stage(kind:"pop",first:0,last:8,curve:"back")
        let hero=keyed.child(keyed.layers[1])
        precondition(hero.entrance.kind=="pop" && hero.entrance.last==10 && hero.exit==keyed.exit)
        var layered=Preset(name:"Reusable",style:keyed.style,entrance:keyed.entrance,exit:keyed.exit,
                           x:keyed.x,y:keyed.y,duration:keyed.duration,slots:keyed.layers.map(Slot.init),keys:keyed.keys)
        let json=try JSONEncoder().encode(Library(items:[layered]))
        precondition(!String(decoding:json,as:UTF8.self).contains("LIGHT"))
        layered.favorite=true;layered.collection="Right side"
        let portable=try JSONEncoder().encode(Library(items:[layered]))
        let imported=try Store.merge(portable,into:[])
        let merged=try Store.merge(portable,into:imported)
        precondition(merged.count==1 && merged[0].favorite==true && merged[0].collection=="Right side")
        let saved=try Store.library(json)
        model.selected.words?[1].text="FIRE"
        model.selected.words?[1].style.size=0.01
        model.selected.words?[1].onset=0
        model.apply(saved[0])
        precondition(model.selected.layers[1].text=="FIRE" && model.selected.layers[1].style==keyed.layers[1].style)
        precondition(model.selected.layers[1].motion==keyed.layers[1].motion)
        precondition(model.selected.keys==keyed.keys && model.selected.layers[1].onset==keyed.layers[1].onset)
        layered.slots?.removeLast()
        let prior=model.selected
        model.apply(layered)
        precondition(model.selected==prior)
        var fixtures=[Draft]()
        for kind in LayoutKind.allCases {
            model.selected=Draft(text:kind == .letters ? "MOTION":"Light | Dark")
            model.layout(kind)
            fixtures.append(model.selected)
            precondition(model.selected.valid && model.selected.layers.count==(kind == .letters ? 6:2))
        }
        model.selected=Draft(text:"123",count:true)
        fixtures.append(model.selected)
        if CommandLine.arguments.contains("--layouts") {print(String(decoding:try JSONEncoder().encode(fixtures),as:UTF8.self))}
        precondition(model.selected.label(7)=="62" && model.selected.label(14)=="123")
        model.study()
        precondition(!model.history.canUndo)
        let snapshot=model.drafts
        model.manual();model.undoDraft()
        precondition(model.drafts==snapshot && model.history.canRedo)
        model.undoDraft(redo:true)
        precondition(model.drafts.count==3 && model.index==2)
        model.deleteSelected();model.undoDraft()
        precondition(model.index==2 && model.drafts.count==3)
        model.study()
        precondition(!model.history.canUndo && !model.history.canRedo)
        let c=model.context!
        let root=FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at:root,withIntermediateDirectories:false)
        defer {try? FileManager.default.removeItem(at:root)}
        var savedPlan=Archive(token:String(repeating:"a",count:64),drafts:model.drafts,selected:0,analysis:model.editorial,
                              timelineKey:c.key,rate:c.fps,origin:c.start)
        let restored=Store.recover(savedPlan,for:c)
        precondition(restored.count==2 && restored.allSatisfy{!$0.approved && $0.precision=="manual"})
        let data=try JSONEncoder().encode(savedPlan)
        try data.write(to:root.appendingPathComponent(savedPlan.token+".json"))
        try data.write(to:root.appendingPathComponent("Presets.json"))
        savedPlan.timelineKey="another";savedPlan.token=String(repeating:"b",count:64)
        precondition(Store.recover(savedPlan,for:c).isEmpty)
        try JSONEncoder().encode(savedPlan).write(to:root.appendingPathComponent(savedPlan.token+".json"))
        let retired=try Store.retire(c,in:root)
        let remaining=try FileManager.default.contentsOfDirectory(atPath:root.path)
        precondition(retired==1 && remaining.contains("Presets.json") && remaining.contains(savedPlan.token+".json"))
        var settings=Editorial(mode:"Captions")
        settings.lower=10;settings.upper=85;settings.minimum=8;settings.maximum=20
        settings.lines=2;settings.intensity=0.5
        let bounded=settings.suggestions(cues,fps:25,end:15000)
        precondition(bounded.map(\.start)==[10,30,50,70])
        precondition(bounded.allSatisfy{$0.duration<=20 && $0.stop<=85 && $0.entrance.distance==0.03})
        precondition(bounded[0].text=="new\nsensor" && bounded[0].original=="new sensor")
        settings.minimum=22
        precondition(settings.suggestions(cues,fps:25,end:100).isEmpty)
        model.study()
        let review=Plan(model.context,model.approved)
        precondition(review.lanes==2 && review.entries[1].overlap==12 && review.entries[1].directionLinked)
        let bytes=try review.data()
        let object=try JSONSerialization.jsonObject(with:bytes) as! [String:Any]
        precondition(object["token"]==nil && object["entries"] != nil)
        if CommandLine.arguments.contains("--plan") {print(String(decoding:bytes,as:UTF8.self))}
        model.editorial.lower=25;model.editorial.upper=47;model.manualRange()
        precondition(model.selected.original=="light changes" && !model.selected.approved)
        model.context?.fonts=["Avenir Next":["Heavy","Demi Bold"]]
        precondition(!model.missingFonts(model.drafts[0]) && model.missing(TypeStyle()))
        precondition(model.families==["Avenir Next"] && model.faces("Avenir Next").count==2)
        var styled=Draft(text:"First word")
        styled.style=TypeStyle(font:"Avenir Next",face:"Heavy",spacing:1.5,outline:0.02,hollow:true)
        precondition(styled.valid && styled.style.hasFinish)
        let attributed=FinishedLabel(style:styled.style,pose:Pose(styled,20,1),size:48).formatted()
        precondition((attributed.attribute(.strokeWidth,at:0,effectiveRange:nil) as! Double)>0)
        precondition((attributed.attribute(.kern,at:5,effectiveRange:nil) as! Double)>0)
        for scale in [1,2] {
            let base=TimeBase(rate:Double(scale)*30000/1001,drop:true)
            precondition(base.parse("00:01:00;00",.timecode)==nil)
            precondition(base.parse("00:10:00;00",.timecode)==17982*scale)
            for i in 0..<1440 {
                let boundary=(i*1800-2*(i-i/10))*scale
                for frame in [max(0,boundary-1),boundary,boundary+1] {
                    precondition(base.parse(base.display(frame,.timecode),.timecode)==frame)
                }
            }
        }
        let base=TimeBase(rate:24000/1001,drop:false)
        precondition(base.parse("01:00:00:00",.timecode)==86400)
        for f in [0,1,1500,86400,89999] {precondition(base.parse(base.display(f,.seconds),.seconds)==f)}
        var reveal=Draft(text:"TYPE");reveal.keys=[MotionKey(channel:"End",frame:0,value:0,curve:"linear"),
            MotionKey(channel:"End",frame:20,value:1,curve:"linear")]
        precondition(reveal.valid && Pose(reveal,10,1).text=="TY")
        let said={(t:String) in t.split(separator:" ").enumerated().map{Cue(text:String($1),start:$0*5,stop:$0*5+5,provider:"t",precision:"word",group:"g")}}
        precondition(Editorial.tidy(said("this problem with this camera is that")).map(\.text).joined(separator:" ")=="this problem with this camera")
        precondition(Editorial.tidy(said("mainly shooting in these studio environments but")).map(\.text).joined(separator:" ")=="mainly shooting in these studio environments")
        precondition(Editorial.tidy(said("and so it works")).map(\.text).joined(separator:" ")=="it works")
        let snapper=Studio();let savedGrid=snapper.gridDivisions;snapper.gridDivisions=4
        precondition(abs(snapper.gridSnap(0.33)-0.3)<1e-9 && abs(snapper.gridSnap(0.98)-0.9)<1e-9 && abs(snapper.gridSnap(0.5)-0.5)<1e-9)
        snapper.gridDivisions=savedGrid
        var phrase=Draft(text:"I bought the FX5 to replace my camera");phrase.x=0.5;phrase.y=0.5
        for look in WordLayout.looks {
            let rows=WordLayout.build(phrase,hero:3,aspect:1.5,offsets:[],look:look)
            precondition(rows.count==8 && rows.filter(\.main).count==1 && rows[3].main && rows.map(\.text)[3]=="FX5")
            precondition(rows.allSatisfy{abs($0.dx)<0.46 && abs($0.dy)<0.46 && $0.style.size>0}, "\(look) stays in frame")
            precondition(rows[3].style.size>rows[0].style.size*1.5, "\(look) big word is bigger")
        }
        let line=WordLayout.build(phrase,hero:3,aspect:1.5,offsets:[],look:"line")
        precondition(zip(line,line.dropFirst()).allSatisfy{$0.dx<$1.dx}, "line reads left to right")
        let column=WordLayout.build(phrase,hero:3,aspect:1.5,offsets:[],look:"column")
        precondition(column[3].dy>column[0].dy && column[7].dy>column[3].dy, "column reads top to bottom")
        let bulk=Studio()
        bulk.drafts=(0..<300).reversed().map { n in
            var d=Draft();d.start=n*100;d.stop=d.start+96
            d.exit.kind="drift";d.exit.angle=Double(n);return d
        }
        let begin=Date()
        let plan=bulk.approved
        print("300 linked drafts",Date().timeIntervalSince(begin),"s")
        precondition(plan.count==300 && plan.first?.entrance.angle==298 && plan[298].entrance.angle==0)
        bulk.selected.style.size=0.18;bulk.batchEdit(.type)
        precondition(bulk.includedCount==1 && bulk.drafts[299].style.size==0.18)
        bulk.batchEdit(.include);precondition(bulk.includedCount==300)
        bulk.batchEdit(.exclude);precondition(bulk.includedCount==0)
        print("Swift checks passed")
    }
}
