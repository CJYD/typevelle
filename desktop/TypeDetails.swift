import SwiftUI

extension Studio {
    var families:[String] {
        guard let fonts=context?.fonts,!fonts.isEmpty else {return TypeStyle.families}
        return fonts.keys.sorted{$0.localizedStandardCompare($1) == .orderedAscending}
    }
    func faces(_ name:String)->[String] {
        context?.fonts?[name] ?? TypeStyle.faces(name)
    }
    func missing(_ style:TypeStyle)->Bool {
        guard let catalog=context?.fonts,!catalog.isEmpty else {return false}
        return catalog[style.font]?.contains(style.face) != true
    }
    func missingFonts(_ item:Draft)->Bool {
        item.layers.isEmpty ? missing(item.style):item.layers.contains{missing($0.style)}
    }
}
struct FontControls:View {
    @ObservedObject var model:Studio
    @Binding var style:TypeStyle
    var body:some View {
        let families=model.families
        let faces=model.faces(style.font)
        HStack {
            Picker("Font",selection:Binding(get:{style.font},set:{name in
                var next=style;next.font=name
                let list=model.faces(name)
                if !list.contains(next.face) {next.face=list.contains("Regular") ? "Regular":(list.first ?? "Regular")}
                style=next
            })) {
                if !families.contains(style.font) {Text(style.font).tag(style.font)}
                ForEach(families,id:\.self){Text($0).tag($0)}
            }.labelsHidden()
            ColorPicker("Fill",selection:$style.tint,supportsOpacity:false).labelsHidden()
        }
        Picker("Face",selection:$style.face) {
            if !faces.contains(style.face) {Text(style.face).tag(style.face)}
            ForEach(faces,id:\.self){Text($0).tag($0)}
        }
        if model.missing(style) {
            Text("Unavailable in Fusion. Choose an installed face.").foregroundStyle(Color.amberInk)
            Button("Use Open Sans Semibold"){style.font="Open Sans";style.face="Semibold"}
                .disabled(model.missing(TypeStyle()))
        }
    }
}
extension TypeStyle {
    // Resolve names do not always match a font's PostScript name.
    func previewFont(_ size:Double)->Font {
        if let members=NSFontManager.shared.availableMembers(ofFontFamily:font),
           let row=members.first(where:{ $0.count>1 && ($0[1] as? String)?.lowercased()==face.lowercased()}),
           let name=row[0] as? String {
            return .custom(name,size:size)
        }
        let name=font.replacingOccurrences(of:" ",with:"")
        return .custom(name+(face=="Regular" ? "":"-"+face.replacingOccurrences(of:" ",with:"")),size:size)
    }
}
