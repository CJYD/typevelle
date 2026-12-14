import Foundation
@main struct StudioTests {
    @MainActor static func main() throws {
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
        let model=Studio()
        var a=Draft(),b=Draft();a.start=0;b.start=60;b.stop=156;model.drafts=[a,b]
        model.dissolve()
        precondition(model.selected.stop==72 && model.drafts[1].entrance.last==11)
        for f in 0...11 {
            let left=Pose(model.selected,60+f,16/9)
            let right=Pose(model.drafts[1],f,16/9)
            precondition(abs(left.opacity+right.opacity-1)<0.000001)
        }
        let p=Preset(name:"test",style:a.style,entrance:a.entrance,exit:a.exit,x:0.5,y:0.2,duration:96)
        let old=try JSONEncoder().encode(Library(schema:1,items:[p]))
        let migrated=try Store.library(old)
        precondition(migrated[0].y==0.8)
        var invalid=p;invalid.style.color=[]
        let corrupt=try JSONEncoder().encode(Library(items:[invalid]))
        precondition((try? Store.library(corrupt))==nil)
        print("Swift checks passed")
    }
}
