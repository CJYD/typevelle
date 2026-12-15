import SwiftUI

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
                   entrance:Stage(kind:kind,first:0,last:12,angle:angle,curve:"cubic"),
                   exit:Stage(kind:exit,first:47,last:59,angle:angle,curve:"in"),x:x,y:y,duration:60)
        }
    }()
}
struct PresetBrowser:View {
    @ObservedObject var model:Studio
    @State var query=""
    @State var part="All"
    @State var removing:Preset?
    func install(_ p:Preset) {
        switch part {
        case "Type": model.selected.style=p.style
        case "Layout": model.selected.x=p.x;model.selected.y=p.y
        case "Motion":
            var q=p;q.x=model.selected.x;q.y=model.selected.y;q.style=model.selected.style
            model.apply(q)
        default:model.apply(p)
        }
    }
    func store(_ items:[Preset]) {
        do {try Store.save(Library(items:items),"Presets.json");model.presets=items}
        catch {model.status="Could not update preset library."}
    }
    var body:some View {
        VStack(alignment:.leading,spacing:10) {
            TextField("Search presets",text:$query)
            Picker("Apply",selection:$part) {
                ForEach(["All","Type","Layout","Motion"],id:\.self){Text($0).tag($0)}
            }
            ScrollView {
                LazyVStack(alignment:.leading,spacing:8) {
                    ForEach((model.presets+Preset.originals).filter{query.isEmpty || $0.name.localizedCaseInsensitiveContains(query)}) { p in
                        Button {install(p)} label:{
                            HStack {
                                Text("Aa").font(.system(size:19,weight:.semibold,design:p.style.font=="Georgia" ? .serif:.default)).foregroundStyle(p.style.tint)
                                VStack(alignment:.leading) {
                                    Text(p.name)
                                    Text("\(p.style.font) · \(p.entrance.kind)").font(.caption).foregroundStyle(.secondary)
                                }
                                Spacer()
                            }.padding(.vertical,4).contentShape(Rectangle())
                        }.buttonStyle(.plain).contextMenu {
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
        }.confirmationDialog("Delete this local preset?",isPresented:Binding(get:{removing != nil},set:{if !$0 {removing=nil}})) {
            Button("Delete",role:.destructive){if let id=removing?.id {store(model.presets.filter{$0.id != id})}}
        }
    }
}
