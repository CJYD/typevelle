import SwiftUI
import UniformTypeIdentifiers

@main struct Typevelle:App {
    @StateObject private var model=Studio()
    init() {
        if CommandLine.arguments.contains("--self-test") {
            let sample=Studio()
            sample.study()
            guard sample.approved.count==2,sample.approved.allSatisfy(\.valid),
                  sample.approved[1].entrance.angle==205,
                  Bundle.main.url(forResource:"bridge",withExtension:"py",subdirectory:"typevelle") != nil
            else {exit(1)}
            print("Installed study and resources passed")
            exit(0)
        }
    }
    var body:some Scene {
        Window("Typevelle",id:"studio") {
            Workspace(model:model).preferredColorScheme(.dark)
                .frame(minWidth:model.compact ? 360 : 960,minHeight:620)
                .onAppear {
                    NSApp.setActivationPolicy(.regular)
                    NSApp.activate(ignoringOtherApps:true)
                    if CommandLine.arguments.contains("--study") {model.study()}
                    else {model.run("read")}
                }
        }.defaultSize(width:1240,height:790)
        .windowResizability(.contentMinSize)
        .commands {
            CommandGroup(replacing:.undoRedo) {
                Button("Undo Draft Edit"){model.undoDraft()}.keyboardShortcut("z")
                Button("Redo Draft Edit"){model.undoDraft(redo:true)}.keyboardShortcut("z",modifiers:[.command,.shift])
            }
            CommandMenu("Studio") {
                Button("Search Transcript"){
                    if model.compact {model.toggleLayout()}
                    model.section="Transcript";model.side=true;model.searchRequest+=1
                }.keyboardShortcut("f")
                Button("Open White Stack Study"){model.study()}
                Button("Recover Previous Drafts"){model.revisit()}
                    .disabled(model.busy || model.context?.lab != true)
                Button("Archive Older Plan Cache…"){model.confirmArchive=true}
                    .disabled(model.busy || model.context?.lab != true)
                Button("Save Plan"){model.saveDrafts()}.keyboardShortcut("s")
                Button("Refresh Resolve"){model.run("read")}.keyboardShortcut("r")
                Button("New Title"){model.manual()}.keyboardShortcut("n")
                Button("Duplicate Title") {
                    var copy=model.selected;copy.id=UUID();copy.y=clamp(copy.y+0.08)
                    model.drafts.append(copy);model.select(model.drafts.count-1)
                }.keyboardShortcut("d")
                Button("Remove Selected Resolve Title…"){model.run("inspectRemoval")}
                    .disabled(model.busy || model.context?.lab != true)
                Button("Toggle Compact"){model.toggleLayout()}.keyboardShortcut("m",modifiers:[.command,.shift])
            }
        }
    }
}
extension Studio {
    func toggleLayout() {
        compact.toggle()
        let isSmall=compact
        DispatchQueue.main.async {
            guard let win=NSApp.keyWindow else {return}
            let old=win.frame
            let width:Double=isSmall ? 420 : min(1240,win.screen?.visibleFrame.width ?? 1240)
            let size=CGSize(width:width,height:min(790,win.screen?.visibleFrame.height ?? 790))
            let rect=NSRect(origin:CGPoint(x:old.midX-size.width/2,y:old.midY-size.height/2),size:size)
            win.setFrame(win.constrainFrameRect(rect,to:win.screen),display:true,animate:true)
        }
    }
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
}
struct SidePanel:View {
    @FocusState var searching:Bool
    @ObservedObject var model:Studio
    var body:some View {
        VStack(alignment:.leading,spacing:10) {
            HStack {
                Menu("Titles") {
                    ForEach(BulkEdit.allCases,id:\.self){edit in
                        Button(edit.rawValue){model.batchEdit(edit)}
                    }
                }.fixedSize().help("Copy from selection to included titles. Changed drafts need fresh approval.")
                Text("\(model.drafts.count)").foregroundStyle(.secondary)
                Spacer()
                SymbolButton("minus","Remove draft"){model.deleteSelected()}
                SymbolButton("plus","Add at playhead"){model.manual()}
            }
            ScrollView {
                LazyVStack(spacing:3) {
                    ForEach(Array(model.drafts.enumerated()),id:\.element.id) { i,item in
                        HStack {
                            Button {model.drafts[i].approved.toggle()} label:{
                                Image(systemName:item.approved ? "checkmark.square.fill" : "square")
                            }.buttonStyle(.plain).accessibilityLabel("Include title")
                            VStack(alignment:.leading,spacing:3) {
                                Text(verbatim:item.layers.isEmpty ? item.text : item.layers.map(\.text).joined(separator:" ")).lineLimit(2)
                                Text("\(item.start)   ·   \(item.reason)").font(.caption).foregroundStyle(.secondary).lineLimit(1)
                            }
                            Spacer()
                        }.padding(8).background(i==model.index ? Color.steel.opacity(0.18):.clear,in:RoundedRectangle(cornerRadius:5))
                            .contentShape(Rectangle()).onTapGesture {model.select(i)}
                    }
                }
            }.frame(minHeight:80,maxHeight:210)
            Divider()
            if model.section=="Transcript" {
                HStack {
                    Text("Dialogue").fontWeight(.semibold);Spacer()
                    SymbolButton("square.and.arrow.down","Import SRT, VTT or JSON"){model.loadTranscript()}
                }
                Picker("Source",selection:$model.track) {
                    Text("Enabled audio").tag(0)
                    ForEach(model.context?.tracks ?? [],id:\.index){track in Text("A\(track.index)  \(track.name)").tag(track.index)}
                }.labelsHidden().disabled(model.studying).onChange(of:model.track){_,_ in model.run("read")}
                HStack {
                    Picker("Mode",selection:$model.editorial.mode) {
                        ForEach(Editorial.modes,id:\.self){Text($0).tag($0)}
                    }.labelsHidden()
                    Button("Analyze"){model.analyze()}
                }
                DisclosureGroup("Analysis settings") {
                    Stepper("\(model.editorial.density) per minute",value:$model.editorial.density,in:1...120)
                    Stepper("Up to \(model.editorial.maxWords) words",value:$model.editorial.maxWords,in:1...25)
                    Stepper("Gap \(model.editorial.gap,specifier:"%.2f") s",value:$model.editorial.gap,in:0...10,step:0.25)
                    if model.editorial.mode=="Captions" {
                        Toggle("Highlight spoken words",isOn:Binding(get:{model.editorial.highlight==true},set:{model.editorial.highlight=$0}))
                    }
                    Stepper("Lines · \(model.editorial.lines ?? 1)",value:Binding(get:{model.editorial.lines ?? 1},set:{model.editorial.lines=$0}),in:1...4)
                    TextField("Priority terms, comma separated",text:$model.editorial.terms)
                }
                TextField("Search transcript",text:$model.search).focused($searching)
                    .onChange(of:model.searchRequest,initial:true){_,n in if n>0 {searching=true}}
                    .onExitCommand {model.search="";searching=false}
                ScrollView {
                    LazyVStack(alignment:.leading,spacing:4) {
                        ForEach(Array((model.context?.cues ?? []).enumerated()),id:\.offset) { _,cue in
                            if model.search.isEmpty || cue.text.localizedCaseInsensitiveContains(model.search) {
                                Button {model.manual(cue)} label:{
                                    HStack {
                                        Text("\(cue.start)").monospacedDigit().foregroundStyle(Color.steel)
                                        Text(verbatim:cue.text).multilineTextAlignment(.leading)
                                        Spacer()
                                    }.contentShape(Rectangle()).padding(.vertical,4)
                                }.buttonStyle(.plain).help("Add \(cue.precision)-timed title")
                            }
                        }
                    }
                }
                Text(model.context?.cues.first?.provider ?? "No dialogue loaded").font(.caption).foregroundStyle(.secondary)
            } else if model.section=="Design" {
                Text("Composition").fontWeight(.semibold)
                Toggle("Safe areas",isOn:$model.guides)
                Toggle("Snap to guides",isOn:$model.snap)
                Toggle("Motion paths",isOn:$model.paths)
                Button("Center title") {model.selected.x=0.5;model.selected.y=0.5}
                Button("Remove reference") {model.reference=nil}
                Spacer()
            } else if model.section=="Presets" {
                TextField("Preset name",text:$model.presetName)
                Button("Save selected style"){model.savePreset()}
                Divider()
                PresetBrowser(model:model)
                Text("Includes type, position and motion. Timing scales to the selected duration.")
                    .font(.caption).foregroundStyle(.secondary)
            } else {
                Text("Entrance").fontWeight(.semibold)
                ForEach(Stage.kinds,id:\.self) { k in
                    Button {model.selected.entrance.kind=k; model.frame=0; model.playing=true} label:{
                        HStack {
                            Image(systemName:k==model.selected.entrance.kind ? "checkmark.circle.fill":"circle")
                            Text(k.capitalized);Spacer()
                        }.padding(4).contentShape(Rectangle())
                    }.buttonStyle(.plain)
                }
                Spacer()
            }
        }.padding(12).background(Color.surface)
    }
}
struct Workspace:View {
    @ObservedObject var model:Studio
    var header:some View {
        HStack(spacing:10) {
            HStack(spacing:0) {
                Text("typevelle").font(.system(size:16,weight:.semibold))
                Text(".").foregroundStyle(Color.steel).font(.system(size:19,weight:.bold))
            }
            if !model.compact {
                Divider().frame(height:16)
                SymbolButton("sidebar.left","Toggle sidebar"){model.side.toggle()}
                Picker("Workspace",selection:$model.section) {
                    ForEach(["Transcript","Design","Animations","Presets"],id:\.self){Text($0).tag($0)}
                }.labelsHidden().pickerStyle(.segmented).frame(width:320)
                    .onChange(of:model.section){_,_ in model.side=true}
            }
            Spacer()
            if let c=model.context {
                Circle().fill(model.studying ? Color.amberInk : Color.mintInk).frame(width:6,height:6)
                if !model.compact {Text(c.name).lineLimit(1).truncationMode(.middle)}
                Text("\(c.width) × \(c.height)  ·  \(c.fps,specifier:"%.3f")").monospacedDigit().foregroundStyle(.secondary)
            }
            SymbolButton("arrow.clockwise","Refresh Resolve"){model.run("read")}
            if !model.compact {SymbolButton("sidebar.right","Toggle inspector"){model.inspector.toggle()}}
            SymbolButton(model.compact ? "arrow.up.left.and.arrow.down.right":"arrow.down.right.and.arrow.up.left","Toggle compact workspace"){model.toggleLayout()}
        }.padding(.horizontal,14).frame(height:46)
    }
    var tools:some View {
        HStack {
            SymbolButton("camera","Grab current Resolve frame"){model.run("reference")}.disabled(model.studying)
            SymbolButton("scope","Seek Resolve to selected title"){model.run("seek")}.disabled(model.context?.lab != true)
            Divider().frame(height:16)
            Button("Fit"){model.zoom=1;model.pan = .zero}.buttonStyle(.plain)
            SymbolButton("minus.magnifyingglass","Zoom out"){model.zoom=max(0.25,model.zoom/1.25)}
            Text("\(Int(model.zoom*100))%").monospacedDigit().foregroundStyle(.secondary)
            SymbolButton("plus.magnifyingglass","Zoom in"){model.zoom=min(8,model.zoom*1.25)}
            Spacer()
            Toggle(isOn:$model.guides){Image(systemName:"viewfinder")}.help("Safe areas")
            Toggle(isOn:$model.snap){Image(systemName:"dot.scope")}.help("Snap to guides")
            Toggle(isOn:$model.paths){Image(systemName:"point.topleft.down.to.point.bottomright.curvepath")}.help("Motion path")
        }.toggleStyle(.button).padding(.horizontal,12).frame(height:35)
    }
    var footer:some View {
        HStack {
            if model.busy {ProgressView().controlSize(.small)}
            Text(model.status).lineLimit(2).foregroundStyle(.secondary).help(model.status)
            Spacer()
            if model.generating {
                Button("Cancel"){model.worker?.cancel()}
            } else {
                Button("Review  ·  \(model.includedCount)"){model.review=true}
                    .disabled(model.includedCount==0 || model.busy)
                    .buttonStyle(.borderedProminent).tint(Color.steel).foregroundStyle(.black)
            }
        }.padding(.horizontal,12).frame(height:42)
    }
    var body:some View {
        VStack(spacing:0) {
            header
            Divider()
            if model.compact {
                StageCanvas(model:model).frame(height:180)
                HStack {
                    Button("Analyze"){model.analyze()}
                    SymbolButton("plus","Add title"){model.manual()}
                    Picker("Title",selection:Binding(get:{model.index},set:{model.select($0)})) {
                        ForEach(model.drafts.indices,id:\.self){i in Text(model.drafts[i].text).tag(i)}
                    }.labelsHidden()
                    SymbolButton(model.playing ? "pause":"play","Play"){model.playing.toggle()}
                }.padding(8)
                Menu("Presets") {
                    ForEach(model.presets+Preset.originals) {p in Button(p.name){model.apply(p)}}
                }.padding(.horizontal,12)
                Inspector(model:model)
                MotionStrip(model:model).frame(height:0).clipped().hidden()
            } else {
                HSplitView {
                    if model.side {SidePanel(model:model).frame(minWidth:180,idealWidth:227,maxWidth:360)}
                    VStack(spacing:0) {
                        tools
                        StageCanvas(model:model)
                        MotionStrip(model:model)
                    }.frame(minWidth:396)
                    if model.inspector {Inspector(model:model).frame(minWidth:248,idealWidth:268,maxWidth:350)}
                }
            }
            Divider()
            footer
        }.font(.system(size:12)).controlSize(.small).background(Color.graphite)
            .onReceive(NotificationCenter.default.publisher(for:NSApplication.willTerminateNotification)){_ in model.saveDrafts()}
            .onDisappear {model.saveDrafts()}
            .onReceive(model.$drafts.debounce(for:.milliseconds(500),scheduler:RunLoop.main)){_ in model.saveDrafts()}
            .alert("Archive prior revisions of this timeline?",isPresented:$model.confirmArchive) {
                Button("Cancel",role:.cancel){}
                Button("Archive") {
                    guard let context=model.context,context.lab else {return}
                    do {model.status="Archived \(try Store.retire(context)) prior revisions locally"}
                    catch {model.status="Check the archive in Application Support."}
                }
            } message:{Text("Moves older bound plans out of the active cache. Your current plan, receipts and presets stay in place.")}
            .alert("Remove selected Typevelle title?",isPresented:$model.confirmRemoval) {
                Button("Keep",role:.cancel){model.pendingReceipt=nil}
                Button("Remove",role:.destructive){model.run("remove")}
            } message:{
                Text("\(model.removalLabel). This removes one clip from the active lab timeline. Fusion and placement matched the saved receipt. External effects may be undetectable. Draft undo cannot restore the clip.")
            }
            .alert("Resolve operation stopped",isPresented:$model.showIssue) {
                Button("OK",role:.cancel){}
            } message:{Text(model.status)}
            .tint(Color.steel).sheet(isPresented:$model.review){Review(model:model)}
    }
}
struct Review:View {
    @ObservedObject var model:Studio
    var body:some View {
        VStack(alignment:.leading,spacing:14) {
            Text("Review titles").font(.title2.weight(.medium))
            Text(model.context?.name ?? "Offline").foregroundStyle(.secondary)
            if model.includedCount>300 {Text("Include at most 300 titles per job.").foregroundStyle(Color.amberInk)}
            if model.includedCount>100 && model.approved.contains(where:{$0.profile=="Cinematic" || $0.layers.count>1}) {
                Text("Large plan with motion blur or layered titles. Test a short range before generating the whole timeline.").foregroundStyle(Color.amberInk)
            }
            List(model.approved) { item in
                HStack {
                    VStack(alignment:.leading) {
                        Text(verbatim:item.layers.isEmpty ? item.text : item.layers.map(\.text).joined(separator:" "))
                        Text("\(item.cost)  ·  \(item.precision)  ·  \(item.entrance.kind) → \(item.exit.kind)").font(.caption).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Text("\(item.start) – \(item.stop)").monospacedDigit()
                    if !item.valid {Image(systemName:"exclamationmark.triangle").foregroundStyle(Color.amberInk)}
                }
            }
            Text(model.context?.lab==true ? "Creates a new timeline copy in the lab. Existing timelines remain intact." : "Generation is limited to the approved Typevelle lab.")
            HStack {
                Button("Back"){model.review=false}.keyboardShortcut(.cancelAction)
                Spacer()
                Button("Generate on copy"){model.review=false; model.run("generate")}
                    .disabled(model.context?.lab != true || !(1...300).contains(model.includedCount) || !model.approved.allSatisfy(\.valid))
            }
        }.padding(22).frame(width:510,height:380)
    }
}
