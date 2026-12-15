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
            }.labelsHidden().fixedSize()
            Spacer(minLength:8)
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
    func previewName()->String {
        if let members=NSFontManager.shared.availableMembers(ofFontFamily:font),
           let row=members.first(where:{ $0.count>1 && ($0[1] as? String)?.lowercased()==face.lowercased()}),
           let name=row[0] as? String {
            return name
        }
        let name=font.replacingOccurrences(of:" ",with:"")
        return name+(face=="Regular" ? "":"-"+face.replacingOccurrences(of:" ",with:""))
    }
}

struct FinishControls:View {
    @Binding var style:TypeStyle
    @Binding var text:String
    func slider(_ name:String,_ property:WritableKeyPath<TypeStyle,Double?>,_ range:ClosedRange<Double>,_ initial:Double=0)->some View {
        HStack {
            Text(name).frame(width:72,alignment:.leading)
            Slider(value:Binding(get:{style[keyPath:property] ?? initial},set:{value in
                style[keyPath:property]=value
                if property == \.outline && value==0 {style.hollow=false}
            }),in:range)
            Text(style[keyPath:property] ?? initial,format:.number.precision(.fractionLength(2))).monospacedDigit()
        }
    }
    var body:some View {
        DisclosureGroup("Spacing and shading") {
            HStack {
                Menu("Case"){
                    Button("UPPERCASE"){text=text.uppercased()}
                    Button("lowercase"){text=text.lowercased()}
                    Button("Title Case"){text=text.capitalized}
                }
                ColorPicker("Ink",selection:$style.accentInk,supportsOpacity:false)
            }
            slider("Lines",\.line,0.3...3,1)
            slider("Words",\.spacing,0.2...3,1)
            slider("Outline",\.outline,0...0.2)
            Toggle("Outline only",isOn:Binding(get:{style.hollow==true},set:{value in
                style.hollow=value
                if value && (style.outline ?? 0)==0 {style.outline=0.025}
            }))
            slider("Shadow",\.shadow,0...1)
            slider("Highlight",\.background,0...1)
            Text("Shading and spacing are approximate in preview.").font(.caption).foregroundStyle(.secondary)
        }
    }
}

extension TypeStyle {
    var hasFinish:Bool {
        (outline ?? 0)>0 || (background ?? 0)>0 || (shadow ?? 0)>0 || (line ?? 1) != 1 || (spacing ?? 1) != 1
    }
}
struct FinishedLabel:NSViewRepresentable {
    var style:TypeStyle
    var pose:Pose
    var size:Double
    func makeNSView(context:NSViewRepresentableContext<FinishedLabel>)->NSTextField {
        let field=NSTextField(labelWithString:"")
        field.maximumNumberOfLines=0
        field.lineBreakMode = .byClipping
        return field
    }
    func updateNSView(_ field:NSTextField,context:NSViewRepresentableContext<FinishedLabel>) {
        field.attributedStringValue=formatted()
    }
    func formatted()->NSAttributedString {
        let paragraph=NSMutableParagraphStyle()
        paragraph.alignment = .center
        paragraph.lineHeightMultiple=style.line ?? 1
        let font=NSFont(name:style.previewName(),size:size) ?? NSFont.systemFont(ofSize:size)
        let tracking=(pose.tracking-1)*size*0.55
        let ink=NSColor(style.accentInk)
        var attributes:[NSAttributedString.Key:Any]=[.font:font,.kern:tracking,
            .foregroundColor:NSColor(style.tint),.paragraphStyle:paragraph]
        if let width=style.outline,width>0 {
            let hollow=style.hollow==true
            attributes[.strokeWidth]=width*(hollow ? 130 : -130)
            attributes[.strokeColor]=hollow ? NSColor(style.tint):ink
        }
        if let opacity=style.background,opacity>0 {attributes[.backgroundColor]=ink.withAlphaComponent(opacity)}
        if let opacity=style.shadow,opacity>0 {
            let shadow=NSShadow()
            shadow.shadowOffset=CGSize(width:size*0.08,height:-size*0.08)
            shadow.shadowBlurRadius=size*0.08;shadow.shadowColor=NSColor.black.withAlphaComponent(opacity)
            attributes[.shadow]=shadow
        }
        let result=NSMutableAttributedString(string:pose.text.isEmpty ? " ":pose.text,attributes:attributes)
        let text=result.string as NSString
        for i in 0..<text.length where text.character(at:i)==32 {
            result.addAttribute(.kern,value:tracking+((style.spacing ?? 1)-1)*size*0.3,range:NSRange(location:i,length:1))
            result.removeAttribute(.backgroundColor,range:NSRange(location:i,length:1))
        }
        return result
    }
    func sizeThatFits(_ proposal:ProposedViewSize,nsView:NSTextField,context:NSViewRepresentableContext<FinishedLabel>)->CGSize? {
        let bounds=nsView.attributedStringValue.boundingRect(with:NSSize(width:100000,height:100000),options:[.usesLineFragmentOrigin,.usesFontLeading])
        return CGSize(width:ceil(bounds.width)+6,height:ceil(bounds.height)+4)
    }
}
