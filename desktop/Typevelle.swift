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
            CommandGroup(after:.toolbar) {
                Button("Zoom In"){model.zoomIn()}.keyboardShortcut("=")
                Button("Zoom Out"){model.zoomOut()}.keyboardShortcut("-")
                Button("Zoom to Fit"){model.zoomToFit()}.keyboardShortcut("0")
                Button("Actual Pixels"){model.zoomToActual()}.keyboardShortcut("1")
                Divider()
            }
            CommandMenu("Titles") {
                Button("Suggest Titles"){model.analyze()}.keyboardShortcut("t",modifiers:[.command,.shift])
                Divider()
                ForEach(BulkEdit.allCases,id:\.self){edit in Button(edit.rawValue){model.batchEdit(edit)}}
            }
            CommandMenu("Studio") {
                Button("Search Transcript"){
                    if model.compact {model.toggleLayout()}
                    model.section="Transcript";model.side=true;model.searchRequest+=1
                }.keyboardShortcut("f")
                Button("Open White Stack Study"){model.study()}
                Button("Recover Previous Drafts"){model.revisit()}
                    .disabled(model.busy || model.context?.writable != true)
                Button("Archive Older Plan Cache…"){model.confirmArchive=true}
                    .disabled(model.busy || model.context?.writable != true)
                Button("Save Plan"){model.saveDrafts()}.keyboardShortcut("s")
                Button("Refresh Resolve"){model.run("read")}.keyboardShortcut("r")
                Button("New Title"){model.manual()}.keyboardShortcut("n")
                Button("Duplicate Title") {
                    var copy=model.selected;copy.id=UUID();copy.nextTitle=nil;copy.handoff=nil;copy.y=clamp(copy.y+0.08)
                    model.drafts.append(copy);model.select(model.drafts.count-1)
                }.keyboardShortcut("d")
                Button("Remove Selected Typevelle Title…"){model.run("inspectRemoval")}
                    .disabled(model.busy || model.context?.writable != true)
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
}
struct SidePanel:View {
    @ObservedObject var model:Studio
    var body:some View {
        VSplitView {
            ScriptPanel(model:model).padding(12).frame(minHeight:220,maxHeight:.infinity)
            TitleList(model:model).padding(12).frame(minHeight:120,idealHeight:210)
        }.background(Color.surface)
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
                SymbolButton("sidebar.left","Show or hide script and titles"){model.side.toggle()}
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
            SymbolButton("camera","Show the current Resolve frame behind the preview"){model.run("reference")}.disabled(model.studying || model.busy)
            SymbolButton("scope","Move Resolve's playhead to this title"){model.run("seek")}.disabled(model.studying || model.busy)
            Divider().frame(height:16)
            Button("Fit"){model.zoomToFit()}.buttonStyle(.plain).font(.system(size:13)).frame(height:24)
                .foregroundStyle(model.fitted ? Color.steel:.primary)
                .help("Fit the whole frame between the side panels (⌘0)")
            SymbolButton("minus.magnifyingglass","Zoom out (⌘−)"){model.zoomOut()}
                .disabled(model.zoom<=Studio.zoomRange.lowerBound)
            Menu(model.zoomLabel) {
                Button("Fit to window"){model.zoomToFit()}
                Button("Actual pixels (100%)"){model.zoomToActual()}
                Divider()
                ForEach([0.25,0.5,2.0],id:\.self) { f in
                    Button("\(Int(f*100))% of actual"){
                        let screen=NSScreen.main?.backingScaleFactor ?? 2
                        model.setZoom(f*Double(model.context?.width ?? 1920)/max(1,model.fitWidth*screen))
                    }
                }
            }.menuStyle(.borderlessButton).menuIndicator(.hidden).fixedSize().monospacedDigit()
                .help("Zoom level. 100% shows actual timeline pixels.")
            SymbolButton("plus.magnifyingglass","Zoom in (⌘+)"){model.zoomIn()}
                .disabled(model.zoom>=Studio.zoomRange.upperBound)
            Spacer()
            ToggleIcon("viewfinder","Safe areas",isOn:$model.guides)
            ToggleIcon("dot.scope","Snap to guides",isOn:$model.snap)
            ToggleIcon("squareshape.split.3x3","Snapping grid inside the title-safe area",isOn:$model.grid)
            if model.grid {
                Menu("\(model.gridDivisions)×\(model.gridDivisions)") {
                    ForEach([2,4,6,8,12],id:\.self){n in Button("\(n) × \(n)"){model.gridDivisions=n}}
                }.menuStyle(.borderlessButton).fixedSize().monospacedDigit().help("Grid size")
            }
            ToggleIcon("point.topleft.down.to.point.bottomright.curvepath","Motion path",isOn:$model.paths)
            if model.reference != nil {
                SymbolButton("photo.badge.minus","Remove Resolve frame from the background"){model.reference=nil}
            }
        }.padding(.horizontal,12).frame(height:35)
    }
    var footer:some View {
        HStack {
            if model.busy {ProgressView().controlSize(.small)}
            Text(model.status).lineLimit(2).foregroundStyle(.secondary).help(model.status)
            Spacer()
            if model.generating {
                Button("Cancel"){model.worker?.cancel()}
            } else {
                Button("Add to Resolve  ·  \(model.includedCount)"){model.review=true}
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
                    Button("Suggest"){model.analyze()}.help("Suggest titles from the script")
                    SymbolButton("plus","New title at playhead"){model.manual()}
                    Picker("Title",selection:Binding(get:{model.index},set:{model.select($0)})) {
                        ForEach(model.drafts.indices,id:\.self){i in Text(model.drafts[i].text).tag(i)}
                    }.labelsHidden()
                    SymbolButton(model.playing ? "pause":"play","Play"){model.playing.toggle()}
                }.padding(8)
                Inspector(model:model)
                MotionStrip(model:model).frame(height:0).clipped().hidden()
            } else {
                HSplitView {
                    if model.side {SidePanel(model:model).frame(minWidth:220,idealWidth:260,maxWidth:380)}
                    VStack(spacing:0) {
                        tools
                        StageCanvas(model:model)
                        MotionStrip(model:model)
                    }.frame(minWidth:396)
                    if model.inspector {Inspector(model:model).frame(minWidth:270,idealWidth:300,maxWidth:380)}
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
                    guard let context=model.context,context.writable else {return}
                    do {model.status="Archived \(try Store.retire(context)) prior revisions locally"}
                    catch {model.status="Check the archive in Application Support."}
                }
            } message:{Text("Moves older bound plans out of the active cache. Your current plan, receipts and presets stay in place.")}
            .alert("Remove selected Typevelle title?",isPresented:$model.confirmRemoval) {
                Button("Keep",role:.cancel){model.pendingReceipt=nil}
                Button("Remove",role:.destructive){model.run("remove")}
            } message:{
                Text("\(model.removalLabel). This removes one Typevelle clip from the open timeline. Its contents and placement match what Typevelle added. Changes made elsewhere in Resolve may not be detected, and Typevelle's undo can't bring the clip back.")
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
        let plan=Plan(model.context,model.approved)
        let writable=model.context?.writable==true
        let ready=writable && (1...300).contains(model.includedCount) && plan.entries.allSatisfy(\.available)
            && !model.approved.contains(where:model.missingFonts)
        VStack(alignment:.leading,spacing:14) {
            VStack(alignment:.leading,spacing:4) {
                Text("Add \(model.includedCount) title\(model.includedCount==1 ? "":"s") to Resolve").font(.title2.weight(.medium))
                Text("\(model.context?.project ?? "Offline") · \(model.context?.name ?? "")").foregroundStyle(.secondary)
            }
            if model.includedCount>300 {Text("Include at most 300 titles at a time.").foregroundStyle(Color.amberInk)}
            if model.includedCount>100 && model.approved.contains(where:{$0.profile=="Cinematic" || $0.layers.count>1}) {
                Text("Large plan with motion blur or word stacks. Try a short range first.").foregroundStyle(Color.amberInk)
            }
            List(plan.entries) { entry in
                let item=entry.title
                HStack {
                    VStack(alignment:.leading,spacing:2) {
                        Text(verbatim:entry.display)
                        HStack(spacing:6) {
                            Text("\(Stage.title(item.entrance.kind)) in, \(Stage.title(item.exit.kind)) out")
                            if entry.directionLinked {Text("· follows previous exit").foregroundStyle(Color.steel)}
                        }.font(.caption).foregroundStyle(.secondary)
                    }
                    Spacer()
                    if model.missingFonts(item) {Text("Missing font").foregroundStyle(Color.amberInk)}
                    if !entry.available {Image(systemName:"exclamationmark.triangle").foregroundStyle(Color.amberInk).help("Outside the timeline or invalid timing")}
                    Text(model.clock(item.start)).monospacedDigit().foregroundStyle(.secondary)
                }
            }
            Picker("Add to",selection:$model.destination) {
                Text("This timeline").tag("timeline")
                Text("A copy of this timeline").tag("copy")
            }.pickerStyle(.radioGroup).disabled(!writable)
            Group {
                if !writable {
                    Text(model.studying ? "This is the offline sample. Refresh Resolve to add titles to your timeline." :
                            "This project is read-only for Typevelle. It adds titles only in local project libraries.")
                } else if model.destination=="timeline" {
                    Text("Puts titles on Typevelle's own “TYPEVELLE — Titles” tracks on top, adding a track only where titles overlap. Your clips, audio and other tracks aren't moved or changed. To remove a title later, select it in Resolve and choose Studio → Remove Selected Typevelle Title.")
                } else {
                    Text("Makes a copy of this timeline with the titles on new tracks. The original stays exactly as it is.")
                }
            }.font(.callout).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
            HStack {
                Button("Back"){model.review=false}.keyboardShortcut(.cancelAction)
                Spacer()
                Button("Export JSON…"){model.exportPlan()}
                Button(model.destination=="copy" ? "Add to copy":"Add titles"){model.review=false; model.run("generate")}
                    .keyboardShortcut(.defaultAction).disabled(!ready)
            }
        }.padding(22).frame(width:600,height:500)
    }
}
