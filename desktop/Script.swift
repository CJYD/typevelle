import SwiftUI
import UniformTypeIdentifiers

/// Wraps children onto as many lines as they need, like text.
struct FlowLayout:Layout {
    var spacing:CGFloat=3
    var lineSpacing:CGFloat=4
    func sizeThatFits(proposal:ProposedViewSize,subviews:Subviews,cache:inout ())->CGSize {
        let width=proposal.width ?? 260
        var x:CGFloat=0,y:CGFloat=0,line:CGFloat=0,widest:CGFloat=0
        for view in subviews {
            let size=view.sizeThatFits(.unspecified)
            if x>0 && x+size.width>width {y+=line+lineSpacing;x=0;line=0}
            x+=size.width+spacing;line=max(line,size.height);widest=max(widest,x)
        }
        return CGSize(width:min(width,widest),height:y+line)
    }
    func placeSubviews(in bounds:CGRect,proposal:ProposedViewSize,subviews:Subviews,cache:inout ()) {
        var x=bounds.minX,y=bounds.minY,line:CGFloat=0
        for view in subviews {
            let size=view.sizeThatFits(.unspecified)
            if x>bounds.minX && x+size.width>bounds.maxX {y+=line+lineSpacing;x=bounds.minX;line=0}
            view.place(at:CGPoint(x:x,y:y),proposal:ProposedViewSize(size))
            x+=size.width+spacing;line=max(line,size.height)
        }
    }
}

extension Studio {
    func loadTranscript() {
        let panel=NSOpenPanel()
        panel.allowedContentTypes=["srt","vtt","json"].compactMap{UTType(filenameExtension:$0)}
        if panel.runModal() == .OK, let url=panel.url {
            do {
                guard try url.resourceValues(forKeys:[.fileSizeKey]).fileSize ?? 0 < 8_000_000 else {
                    status="File too large"; return
                }
                run("import",text:try String(contentsOf:url,encoding:.utf8),kind:url.pathExtension.lowercased())
            } catch {status="Could not read UTF-8 transcript"}
        }
    }
    /// Spoken lines: consecutive cues that share a transcript segment.
    var paragraphs:[[Int]] {
        guard let cues=context?.cues,!cues.isEmpty else {return []}
        var result=[[Int]](),current=[Int]()
        for i in cues.indices {
            if let last=current.last,cues[last].group != cues[i].group || current.count>=40 {result.append(current);current=[]}
            current.append(i)
        }
        if !current.isEmpty {result.append(current)}
        return result
    }
    /// The draft whose source dialogue includes this cue, if any.
    func titleIndex(for cue:Cue)->Int? {
        drafts.indices.last {i in drafts[i].sourceCues?.contains(where:{$0.start==cue.start && $0.text==cue.text}) == true}
    }
    func clock(_ frame:Int)->String {
        let fps=max(1,context?.fps ?? 24)
        let s=Int(Double(frame-(context?.start ?? 0))/fps)
        return String(format:"%d:%02d",s/60,s%60)
    }
    static let newTitleStyles=["Stack","Line","Column","Cascade"]
    func makeTitle() {
        guard let c=context,let range=scriptRange,c.cues.indices.contains(range.lowerBound),
              c.cues.indices.contains(range.upperBound) else {return}
        let cues=Array(c.cues[range])
        let text=cues.map(\.text).joined(separator:" ")
        var d=Draft()
        d.text=text;d.original=text;d.sourceCues=cues;d.reason="Transcript"
        d.precision=cues.allSatisfy{$0.precision=="word"} ? "word":cues[0].precision
        d.start=cues[0].start
        let fps=max(1,c.fps)
        let spoken=cues.last!.stop-d.start
        d.fit(max(4,min(c.stop-d.start,max(Int(fps*1.2),spoken+Int(fps*0.6)))))
        d.approved=true
        drafts.append(d);select(drafts.count-1)
        scriptRange=nil
        var note="Added “\(text.count>40 ? String(text.prefix(40))+"…":text)”"
        switch newTitleStyle {
        case "Stack","Line","Column","Cascade","Word stack","One line":
            let look=["Line":"line","One line":"line","Column":"column","Cascade":"cascade"][newTitleStyle] ?? "stack"
            if cues.count<=12 {stack(look:look)} else {note+=" as plain text · looks hold up to 12 words"}
        default:
            if let p=(presets+Preset.originals).first(where:{$0.name==newTitleStyle}) {apply(p)}
        }
        status=note
    }
}

struct ScriptPanel:View {
    @ObservedObject var model:Studio
    @FocusState var searching:Bool
    @State var settings=false
    /// Click a first word, then a last word, like marking in and out points.
    /// Clicking inside the selection starts over from that word.
    func tap(_ i:Int,_ cue:Cue) {
        if let r=model.scriptRange {
            if r.contains(i) {model.scriptRange = r==i...i ? nil : i...i}
            else {model.scriptRange=min(r.lowerBound,i)...max(r.upperBound,i)}
            return
        }
        if !NSEvent.modifierFlags.contains(.shift),let t=model.titleIndex(for:cue) {model.select(t);return}
        model.scriptRange=i...i
    }
    func word(_ i:Int,_ cue:Cue)->some View {
        let picked = model.scriptRange?.contains(i) == true
        let owner=model.titleIndex(for:cue)
        let current=owner==model.index
        let hit = !model.search.isEmpty && cue.text.localizedCaseInsensitiveContains(model.search)
        return Text(verbatim:cue.text)
            .padding(.horizontal,2).padding(.vertical,1)
            .background(picked ? Color.steel.opacity(0.9) : hit ? Color.amberInk.opacity(0.35) : owner != nil ? Color.steel.opacity(current ? 0.32:0.14):.clear,
                        in:RoundedRectangle(cornerRadius:3))
            .foregroundStyle(picked ? Color.black:.primary)
            .contentShape(Rectangle())
            .onTapGesture {tap(i,cue)}
            .help(model.scriptRange != nil ? "Click to extend the selection to here" : owner != nil ? "Already in a title · click to select it, ⇧-click to start a new one" : "Click the first word of a new title")
    }
    var selection:some View {
        let cues=model.context?.cues ?? []
        let r=model.scriptRange ?? 0...0
        let picked=Array(cues[r])
        let text=picked.map(\.text).joined(separator:" ")
        let seconds=Double((picked.last?.stop ?? 0)-(picked.first?.start ?? 0))/max(1,model.context?.fps ?? 24)
        return VStack(alignment:.leading,spacing:8) {
            Text(verbatim:"“\(text)”").lineLimit(2).fontWeight(.medium)
            Text("\(picked.count) word\(picked.count==1 ? "":"s") · \(seconds,specifier:"%.1f") s · click another word to extend")
                .font(.caption).foregroundStyle(.secondary)
            HStack {
                Picker("Style",selection:$model.newTitleStyle) {
                    ForEach(Studio.newTitleStyles,id:\.self){Text($0).tag($0)}
                    Divider()
                    ForEach(model.presets+Preset.originals){p in Text(p.name).tag(p.name)}
                }.labelsHidden().help("Style for the new title")
                Button("Make title"){model.makeTitle()}.keyboardShortcut(.defaultAction)
                    .buttonStyle(.borderedProminent).tint(Color.steel).foregroundStyle(.black)
            }
            Button("Clear selection"){model.scriptRange=nil}.buttonStyle(.plain).foregroundStyle(.secondary).font(.caption)
        }.padding(10).frame(maxWidth:.infinity,alignment:.leading)
            .background(Color.white.opacity(0.05),in:RoundedRectangle(cornerRadius:6))
    }
    var body:some View {
        VStack(alignment:.leading,spacing:8) {
            HStack {
                Text("Script").fontWeight(.semibold)
                Spacer()
                Menu {
                    Picker("Dialogue source",selection:$model.track) {
                        Text("All enabled audio").tag(0)
                        ForEach(model.context?.tracks ?? [],id:\.index){track in Text("A\(track.index)  \(track.name)").tag(track.index)}
                    }.pickerStyle(.inline)
                    Divider()
                    Button("Import SRT, VTT or JSON…"){model.loadTranscript()}
                } label:{Image(systemName:"ellipsis.circle")}
                    .menuStyle(.borderlessButton).menuIndicator(.hidden).fixedSize()
                    .disabled(model.studying).help("Dialogue source and import")
                    .onChange(of:model.track){_,_ in model.run("read")}
            }
            TextField("Search script",text:$model.search).textFieldStyle(.roundedBorder).focused($searching)
                .onChange(of:model.searchRequest,initial:true){_,n in if n>0 {searching=true}}
                .onExitCommand {model.search="";searching=false}
            HStack(spacing:6) {
                Picker("Suggest",selection:$model.editorial.mode) {
                    ForEach(Editorial.modes,id:\.self){Text($0).tag($0)}
                }.labelsHidden().help("What kind of titles to suggest")
                Button("Suggest titles"){model.analyze()}.help("Find lines worth a title, using the chosen mode")
                SymbolButton("slider.horizontal.3","Suggestion settings"){settings=true}
                    .sheet(isPresented:$settings){AnalysisSettings(model:model)}
            }
            ScrollView {
                if model.paragraphs.isEmpty {
                    Text(model.studying ? "The sample has no script. Refresh Resolve to load your timeline's transcript." :
                            "No dialogue found. Transcribe the clip in Resolve, or import SRT, VTT or JSON from the ⋯ menu.")
                        .foregroundStyle(.secondary).padding(.top,8)
                }
                LazyVStack(alignment:.leading,spacing:10) {
                    let cues=model.context?.cues ?? []
                    ForEach(model.paragraphs,id:\.first) { para in
                        if model.search.isEmpty || para.contains(where:{cues[$0].text.localizedCaseInsensitiveContains(model.search)}) {
                            HStack(alignment:.firstTextBaseline,spacing:8) {
                                Text(model.clock(cues[para[0]].start)).font(.caption).monospacedDigit().foregroundStyle(.secondary)
                                    .frame(width:30,alignment:.trailing)
                                FlowLayout {
                                    ForEach(para,id:\.self){i in word(i,cues[i])}
                                }
                            }
                        }
                    }
                }.padding(.vertical,2)
            }
            if model.scriptRange != nil {selection}
        }
    }
}

struct TitleList:View {
    @ObservedObject var model:Studio
    var body:some View {
        VStack(alignment:.leading,spacing:6) {
            HStack {
                Text("Titles").fontWeight(.semibold)
                Text("\(model.includedCount) of \(model.drafts.count) included").font(.caption).foregroundStyle(.secondary)
                Spacer()
                Menu {
                    ForEach(BulkEdit.allCases,id:\.self){edit in Button(edit.rawValue){model.batchEdit(edit)}}
                } label:{Image(systemName:"ellipsis.circle")}
                    .menuStyle(.borderlessButton).menuIndicator(.hidden).fixedSize()
                    .help("Copy the selected title's look to other included titles")
                SymbolButton("plus","New title at playhead (⌘N)"){model.manual()}
                SymbolButton("minus","Delete title"){model.deleteSelected()}
            }
            ScrollView {
                LazyVStack(spacing:2) {
                    let order=model.drafts.indices.sorted{model.drafts[$0].start<model.drafts[$1].start}
                    ForEach(order,id:\.self) { i in
                        let item=model.drafts[i]
                        HStack(spacing:8) {
                            Button {model.drafts[i].approved.toggle()} label:{
                                Image(systemName:item.approved ? "checkmark.circle.fill" : "circle")
                                    .foregroundStyle(item.approved ? Color.steel:.secondary)
                            }.buttonStyle(.plain).help(item.approved ? "Included · click to leave out":"Click to include")
                                .accessibilityLabel(item.approved ? "Included":"Not included")
                            VStack(alignment:.leading,spacing:2) {
                                Text(verbatim:item.layers.isEmpty ? item.text : item.layers.map(\.text).joined(separator:" ")).lineLimit(1)
                                Text("\(model.clock(item.start))  ·  \(item.reason)").font(.caption).foregroundStyle(.secondary).lineLimit(1)
                            }
                            Spacer()
                        }.padding(.horizontal,8).padding(.vertical,5)
                            .background(i==model.index ? Color.steel.opacity(0.18):.clear,in:RoundedRectangle(cornerRadius:5))
                            .contentShape(Rectangle()).onTapGesture {model.select(i)}
                    }
                }
            }
        }
    }
}
