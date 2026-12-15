import SwiftUI
import UniformTypeIdentifiers

extension Preset {
    static let originals:[Preset] = {
        let white=[1.0,1.0,1.0],warm=[0.93,0.75,0.48]
        let specs:[(String,String,String,Double,[Double],Double,Double,String,Double,String)] = [
            ("Aperture","Georgia","Italic",0.11,white,0.5,0.5,"drift",90,"fade"),
            ("Side note","Avenir Next","Demi Bold",0.048,warm,0.26,0.79,"drift",0,"drift"),
            ("Opening credit","Helvetica Neue","Light",0.059,white,0.5,0.46,"tracking",90,"fade"),
            ("Frame count","Menlo","Bold",0.082,white,0.5,0.52,"write",0,"scale"),
            ("Field notes","Georgia","Regular",0.056,warm,0.34,0.32,"turn",45,"drift"),
            ("Cutaway","Open Sans","Extrabold",0.09,white,0.5,0.5,"pop",90,"drift"),
            ("Spec label","Avenir Next","Heavy",0.072,white,0.71,0.28,"scale",180,"fade"),
            ("Quiet caption","Helvetica Neue","Medium",0.044,white,0.5,0.82,"fade",90,"fade")
        ]
        return specs.map { name,font,face,size,color,x,y,kind,angle,exit in
            Preset(name:name,style:TypeStyle(font:font,face:face,size:size,color:color),
                   entrance:Stage(kind:kind,first:0,last:12,angle:angle,curve:"exponential"),
                   exit:Stage(kind:exit,first:47,last:59,angle:angle,curve:"in-exponential"),x:x,y:y,duration:60)
        }
    }()
}
struct PresetBrowser:View {
    @ObservedObject var model:Studio
    @State var query=""
    @State var part="All"
    @State var removing:Preset?
    @State var filter="All"
    @State var group=""
    @State var organizing:Preset?
    var collections:[String] { Array(Set(model.presets.compactMap(\.collection))).sorted() }
    var visible:[Preset] {
        (model.presets+Preset.originals).filter { p in
            (query.isEmpty || p.name.localizedCaseInsensitiveContains(query)) &&
            (filter=="All" || (filter=="Favorites" && p.favorite==true) ||
             (filter=="My presets" && model.presets.contains(where:{$0.id==p.id})) ||
             p.collection.map{"Group/"+$0==filter}==true)
        }
    }
    func update(_ p:Preset) {
        var list=model.presets
        if let i=list.firstIndex(where:{$0.id==p.id}) {list[i]=p}
        else {var copy=p;copy.id=UUID();list.append(copy)}
        store(list)
    }
    func loadFile() {
        let panel=NSOpenPanel()
        panel.allowedContentTypes=[.json];panel.allowsMultipleSelection=false
        guard panel.runModal() == .OK,let url=panel.url else {return}
        do {
            guard let size=try url.resourceValues(forKeys:[.fileSizeKey]).fileSize,size<=8_000_000 else {throw CocoaError(.fileReadTooLarge)}
            let result=try Store.merge(Data(contentsOf:url),into:model.presets)
            let n=result.count-model.presets.count
            guard n>0 else {model.status="No new presets";return}
            model.status="Imported \(n) presets";store(result);filter="My presets"
        } catch {model.status="Check preset version, contents and size. Library unchanged."}
    }
    func exportFile() {
        let panel=NSSavePanel()
        panel.nameFieldStringValue="Typevelle Presets.json";panel.allowedContentTypes=[.json]
        guard panel.runModal() == .OK,let url=panel.url else {return}
        do {
            try JSONEncoder().encode(Library(items:model.presets)).write(to:url,options:.atomic)
            model.status="Exported \(model.presets.count) local presets"
        } catch {model.status="Could not export preset library."}
    }
    func install(_ p:Preset) {
        model.apply(p,part:part)
    }
    func store(_ items:[Preset]) {
        guard items.count<=500,items.allSatisfy(\.safe) else {model.status="Check name or library size.";return}
        do {try Store.save(Library(items:items),"Presets.json");model.presets=items}
        catch {model.status="Could not update preset library."}
    }
    var body:some View {
        VStack(alignment:.leading,spacing:10) {
            TextField("Search presets",text:$query)
            HStack {
                Picker("Collection",selection:$filter) {
                    ForEach(["All","Favorites","My presets"],id:\.self){Text($0).tag($0)}
                    ForEach(collections,id:\.self){Text($0).tag("Group/"+$0)}
                }.labelsHidden()
                Menu("File") {
                    Button("Import JSON…"){loadFile()}
                    Button("Export my presets…"){exportFile()}.disabled(model.presets.isEmpty)
                    Button("Reset filters"){query="";filter="All";part="All"}
                }.fixedSize()
            }
            Picker("Apply",selection:$part) {
                ForEach(["All","Type","Layout","Motion"],id:\.self){Text($0).tag($0)}
            }
            ScrollView {
                LazyVStack(alignment:.leading,spacing:8) {
                    ForEach(visible) { p in
                        Button {install(p)} label:{
                            HStack {
                                Text("Aa").font(.system(size:19,weight:.semibold,design:p.style.font=="Georgia" ? .serif:.default)).foregroundStyle(p.style.tint)
                                VStack(alignment:.leading) {
                                    Text((p.favorite==true ? "★ ":"")+p.name)
                                    if let slots=p.slots,!slots.isEmpty {Text("\(slots.count) layers").font(.caption).foregroundStyle(Color.amberInk)}
                                    Text("\(p.style.font) · \(p.entrance.kind)").font(.caption).foregroundStyle(.secondary)
                                }
                                Spacer()
                            }.padding(.vertical,4).contentShape(Rectangle())
                        }.buttonStyle(.plain).contextMenu {
                            Button(p.favorite==true ? "Remove favorite":"Favorite") {
                                var item=p;item.favorite=p.favorite != true;update(item)
                            }
                            Button("Set collection…"){organizing=p;group=p.collection ?? ""}
                            Button("Duplicate") {
                                var clone=p;clone.id=UUID();clone.name+=" copy";store(model.presets+[clone])
                            }
                            if model.presets.contains(where:{$0.id==p.id}) {
                                Button("Rename to field above"){var list=model.presets;list[list.firstIndex(where:{$0.id==p.id})!].name=model.presetName;store(list)}
                                    .disabled(model.presetName.isEmpty || model.presetName.count>100)
                                Button("Delete preset",role:.destructive){removing=p}
                            }
                        }
                    }
                }
            }
        }.alert("Preset collection",isPresented:Binding(get:{organizing != nil},set:{if !$0 {organizing=nil}})) {
            TextField("Collection name",text:$group)
            Button("Cancel",role:.cancel){}
            Button("Save") {
                if var item=organizing {
                    let name=group.trimmingCharacters(in:.whitespacesAndNewlines)
                    item.collection=name.isEmpty ? nil:name;update(item);filter="All"
                }
            }.disabled(group.count>80)
        }.confirmationDialog("Delete this local preset?",isPresented:Binding(get:{removing != nil},set:{if !$0 {removing=nil}})) {
            Button("Delete",role:.destructive){if let id=removing?.id {store(model.presets.filter{$0.id != id})}}
        }
    }
}
