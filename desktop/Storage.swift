import Foundation

struct Slot:Codable {
    let dx,dy:Double
    let onset:Int
    let style:TypeStyle
    let main:Bool
    let motion:Stage?
    init(_ layer:WordLayer) {
        dx=layer.dx;dy=layer.dy;onset=layer.onset;style=layer.style;main=layer.main;motion=layer.motion
    }
}
struct Preset: Codable,Identifiable {
    var id=UUID()
    var name:String
    var style:TypeStyle
    var entrance,exit:Stage
    var x,y:Double
    var duration:Int
    var favorite:Bool?
    var collection:String?
    var slots:[Slot]?
    var keys:[MotionKey]?
    var safe:Bool {
        guard (collection?.count ?? 0)<=80,(slots?.count ?? 0)<=12,slots?.allSatisfy({
            ($0.motion.map{$0.safe && $0.first==0} ?? true) && $0.style.safe && (0...1).contains(x+$0.dx) && (0...1).contains(y+$0.dy)
            && $0.onset>=0 && $0.onset<exit.first
        }) != false,(4...36000).contains(duration),Draft(stop:duration,keys:keys).keysValid else {return false}
        return !name.isEmpty && name.count<=100 && style.safe && (0...1).contains(x) && (0...1).contains(y)
        && entrance.safe && exit.safe && entrance.last<=exit.first && exit.last<duration && duration<=36000
    }
}
extension TypeStyle {
    var safe:Bool {
        guard (0.3...3).contains(line ?? 1),(0.2...3).contains(spacing ?? 1),
              (0...0.2).contains(outline ?? 0),(0...1).contains(shadow ?? 0),
              (0...1).contains(background ?? 0),hollow != true || (outline ?? 0)>0,
              ink.map({$0.count==3 && $0.allSatisfy{(0...1).contains($0)}}) ?? true else {return false}
        return !font.isEmpty && !face.isEmpty && font.count<=120 && face.count<=120 && color.count==3 &&
        color.allSatisfy{(0...1).contains($0)} && (0.001...1).contains(size) && (0.1...3).contains(tracking)
    }
}
extension Stage {
    var safe:Bool {
        Stage.kinds.contains(kind) && Stage.curves.contains(curve) && Stage.curves.contains(opacity_curve)
        && (0...2).contains(distance) && angle.isFinite && first>=0 && first<last && last<36000
    }
}
struct Archive:Codable {
    var schema=1
    var token:String
    var drafts:[Draft]
    var selected:Int
    var analysis:Editorial
    var imported:[Cue]?
    var timelineKey:String?
    var rate:Double?
    var origin:Int?
}
struct Library:Codable {
    var schema=2
    var items:[Preset]
}
enum Store {
    static var folder:URL {
        FileManager.default.urls(for:.applicationSupportDirectory,in:.userDomainMask)[0]
            .appendingPathComponent("Typevelle",isDirectory:true)
    }
    static func save<T:Encodable>(_ value:T,_ name:String) throws {
        try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true,attributes:[.posixPermissions:0o700])
        let file=folder.appendingPathComponent(name)
        try JSONEncoder().encode(value).write(to:file,options:.atomic)
        try FileManager.default.setAttributes([.posixPermissions:0o600],ofItemAtPath:file.path)
    }
    static func library(_ data:Data) throws -> [Preset] {
        guard data.count<=8_000_000 else {throw CocoaError(.fileReadTooLarge)}
        var library=try JSONDecoder().decode(Library.self,from:data)
        if library.schema==1 {
            for i in library.items.indices { library.items[i].y=1-library.items[i].y }
            library.schema=2
        }
        guard library.schema==2,library.items.count<=500,Set(library.items.map(\.id)).count==library.items.count,
              library.items.allSatisfy(\.safe) else {throw CocoaError(.fileReadCorruptFile)}
        return library.items
    }
    static func merge(_ data:Data,into items:[Preset]) throws -> [Preset] {
        let imported=try library(data)
        let known=Set(items.map(\.id))
        let result=items+imported.filter{!known.contains($0.id)}
        guard result.count<=500 else {throw CocoaError(.fileReadTooLarge)}
        return result
    }
    static func restore(_ context:Context) -> Archive? {
        restoreToken(context.token,in:folder)
    }
    static func restoreToken(_ token:String,in root:URL) -> Archive? {
        let path=root.appendingPathComponent(token+".json")
        guard let data=try? Data(contentsOf:path),
              let value=try? JSONDecoder().decode(Archive.self,from:data),
              value.schema==1,value.token==token,value.drafts.indices.contains(value.selected),
              Set(value.drafts.map(\.id)).count==value.drafts.count,
              value.drafts.allSatisfy({$0.layers.allSatisfy{$0.style.safe && ($0.accent?.valid(36000) ?? true)} && $0.style.safe && $0.entrance.safe && $0.exit.safe &&
                  $0.start>=0 && $0.start<100_000_000 && $0.stop>=0 && $0.stop<100_000_000}),
              (1...120).contains(value.analysis.density), (0...10).contains(value.analysis.gap)
        else {return nil}
        return value
    }
}
extension Studio {
    func saveDrafts() {
        guard let c=context,!studying else {return}
        let imported = ["srt","vtt","json"].contains(c.cues.first?.provider ?? "") ? c.cues : nil
        do {
            try Store.save(Archive(token:c.token,drafts:drafts,selected:index,analysis:editorial,imported:imported,timelineKey:c.key,rate:c.fps,origin:c.start),c.token+".json")
        } catch {status="Could not save this plan locally."}
    }
    func savePreset() {
        let d=selected
        let preset=Preset(name:presetName.trimmingCharacters(in:.whitespaces),style:d.style,
                          entrance:d.entrance,exit:d.exit,x:d.x,y:d.y,duration:d.duration,slots:d.layers.map(Slot.init),keys:d.keys)
        guard presets.count<500,preset.safe else {status="Check preset name, timings and style.";return}
        do {
            try Store.save(Library(items:presets+[preset]),"Presets.json")
            presets.append(preset);presetName="";status="Saved locally"
        } catch { status="Preset could not be saved" }
    }
    func apply(_ preset:Preset, part:String="All") {
        let duration=selected.duration
        guard preset.safe,(4...36000).contains(duration) else {status="Extend the draft first.";return}
        func adjusted(_ stage:Stage)->Stage {
            let ratio=Double(duration-1)/Double(preset.duration-1)
            var result=stage
            result.first=Int((Double(stage.first)*ratio).rounded())
            result.last=Int((Double(stage.last)*ratio).rounded())
            return result
        }
        var d=selected
        let slots=preset.slots ?? []
        let ratio=Double(duration-1)/Double(preset.duration-1)
        if !slots.isEmpty && slots.count != d.layers.count {
            status="Select a layout with \(slots.count) elements to apply this preset.";return
        }
        if part=="All" || part=="Type" {
            d.style=preset.style
            for i in d.layers.indices {
                d.words?[i].style=slots.isEmpty ? preset.style:slots[i].style
            }
        }
        if part=="All" || part=="Layout" {
            d.x=preset.x;d.y=preset.y
            for i in slots.indices {
                d.words?[i].dx=slots[i].dx;d.words?[i].dy=slots[i].dy;d.words?[i].main=slots[i].main
            }
        }
        if part=="All" || part=="Motion" {
            d.entrance=adjusted(preset.entrance);d.exit=adjusted(preset.exit)
            d.keys=preset.keys?.map {key in
                var result=key;result.frame=Int((Double(key.frame)*ratio).rounded());return result
            }
            for i in slots.indices {
                d.words?[i].motion=slots[i].motion.map { stage in
                    var result=adjusted(stage);result.last=max(1,result.last);return result
                }
                d.words?[i].onset=Int((Double(slots[i].onset)*ratio).rounded())
            }
        }
        guard d.valid else {status="Preset needs a longer title.";return}
        selected=d;frame=d.layers.isEmpty ? d.entrance.last:d.exit.first-1;status="Applied "+preset.name
    }
}

extension Store {
    // Old, unbound archives stay accessible only by their exact token.
    static func revisions(_ context:Context, in root:URL=folder) throws -> [URL] {
        let files=try FileManager.default.contentsOfDirectory(at:root,includingPropertiesForKeys:[.contentModificationDateKey,.isRegularFileKey,.isSymbolicLinkKey])
        return files.filter { file in
            let name=file.lastPathComponent
            guard name != context.token+".json",
                  name.range(of:"^[0-9a-f]{64}\\.json$",options:.regularExpression) != nil,
                  let meta=try? file.resourceValues(forKeys:[.isRegularFileKey,.isSymbolicLinkKey]),
                  meta.isRegularFile==true,meta.isSymbolicLink==false,
                  let old=restoreToken(file.deletingPathExtension().lastPathComponent,in:root)
            else {return false}
            return old.timelineKey==context.key
        }.sorted {
            let a=try? $0.resourceValues(forKeys:[.contentModificationDateKey]).contentModificationDate
            let b=try? $1.resourceValues(forKeys:[.contentModificationDateKey]).contentModificationDate
            return (a ?? .distantPast) > (b ?? .distantPast)
        }
    }
    static func recover(_ old:Archive,for context:Context)->[Draft] {
        guard old.timelineKey==context.key,old.token != context.token,old.rate==context.fps,
              old.origin==context.start else {return []}
        return old.drafts.filter{$0.start>=context.start && $0.stop<=context.stop && $0.valid}.map {
            var copy=$0;copy.id=UUID();copy.nextTitle=nil;copy.handoff=nil;copy.approved=false
            if copy.reason != "Added to Resolve" {copy.reason="Recovered · verify sync"}
            copy.precision="manual";copy.onsets=nil
            return copy
        }
    }
    static func retire(_ context:Context,in root:URL=folder) throws -> Int {
        let files=try revisions(context,in:root)
        guard !files.isEmpty else {return 0}
        let archive=root.appendingPathComponent("Archived-"+UUID().uuidString)
        try FileManager.default.createDirectory(at:archive,withIntermediateDirectories:false,attributes:[.posixPermissions:0o700])
        for url in files {
            try FileManager.default.moveItem(at:url,to:archive.appendingPathComponent(url.lastPathComponent))
        }
        return files.count
    }
}
extension Studio {
    func revisit() {
        guard let c=context,c.writable,!busy else {return}
        guard let url=try? Store.revisions(c).first,
              let saved=Store.restoreToken(url.deletingPathExtension().lastPathComponent,in:Store.folder) else {
            status="No earlier saved revision for this timeline.";return
        }
        let additions=Store.recover(saved,for:c).filter { item in
            !drafts.contains(where:{$0.text==item.text && $0.start==item.start && $0.reason==item.reason})
        }
        guard !additions.isEmpty else {status="No compatible new drafts. Check rate, range or origin.";return}
        let initial=drafts.count
        drafts.append(contentsOf:additions);select(initial)
        status="Recovered \(additions.count) of \(saved.drafts.count) · verify sync and include manually"
    }
}
