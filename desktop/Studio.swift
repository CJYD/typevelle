import AppKit
import SwiftUI

struct Cue: Codable, Hashable {
    var text: String
    var start, stop: Int
    var provider, precision, group: String
}
struct Track: Codable { let index: Int; let name: String }
struct Context: Codable {
    let project, name, token, key: String
    let width, height: Int
    let pixel: String
    let fps: Double
    let drop: Bool
    let start, stop: Int
    var playhead: Int
    var warnings: [String]
    let writable: Bool
    let tracks: [Track]
    var cues: [Cue]
    var fonts:[String:[String]]?
    /// [start, stop) of titles Typevelle already placed on this timeline.
    var placed:[[Int]]?
    var aspect: Double {
        let ratio: Double = ["square":1.0,"16:9":1.333333333,"anamorphic":2.0][pixel] ?? 1
        return Double(width) * ratio / Double(height)
    }
}
struct Stage: Codable, Equatable {
    var kind: String
    var first, last: Int
    var angle: Double = 90
    var distance: Double = 0.06
    var curve = "smoothstep"
    var opacity_curve = "linear"
    static let kinds = ["none","fade","slide","drift","scale","pop","tracking","write","turn"]
    static let curves = ["linear","in","out","in-out","cubic","quartic","exponential","smoothstep","overshoot","back","spring","in-cubic","in-exponential"]
}
struct TypeStyle: Codable, Equatable {
    var font = "Open Sans", face = "Semibold"
    var size = 0.062, color = [1.0,1.0,1.0], tracking = 1.0
    var line,spacing,outline,shadow,background:Double?
    var hollow:Bool?
    var ink:[Double]?
    var accentInk:Color {
        get {TypeStyle(color:ink ?? [0,0,0]).tint}
        set {var s=TypeStyle();s.tint=newValue;ink=s.color}
    }
    var tint: Color {
        get { Color(red:color[0],green:color[1],blue:color[2]) }
        set {
            if let c = NSColor(newValue).usingColorSpace(.sRGB) {
                color = [c.redComponent,c.greenComponent,c.blueComponent]
            }
        }
    }
}
struct Draft: Codable, Identifiable, Equatable {
    var id = UUID()
    var text = "Typography in motion."
    var start = 0, stop = 96
    var x = 0.5, y = 0.5
    var style = TypeStyle()
    var entrance = Stage(kind:"drift",first:0,last:14,curve:"exponential")
    var exit = Stage(kind:"fade",first:80,last:95,curve:"in-exponential")
    var quality:String?
    var profile:String {quality ?? "Balanced"}
    var cost:String {profile=="Cinematic" ? "Motion blur":layers.count>1 ? "\(layers.count) layers":"Single layer"}
    var count:Bool?
    var numberValid:Bool {
        guard count==true else {return true}
        guard layers.isEmpty,let n=Int(text), (0...9999999).contains(n) else {return false}
        return String(n)==text
    }
    func label(_ f:Int)->String {
        guard count==true,numberValid,let n=Int(text) else {return text}
        let span=max(1,entrance.last-entrance.first)
        return String((2*n*min(span,max(0,f-entrance.first))+span)/(2*span))
    }
    var keys:[MotionKey]?
    var words:[WordLayer]?
    /// Arrangement of a word title: stack, line, column or cascade.
    var look:String?
    var sourceCues:[Cue]?
    var ruleScore:Int?
    var onsets:[Int]?
    var followPrevious:Bool?
    var nextTitle:UUID?
    var handoff:Handoff?
    var original = "", reason = "Manual", precision = "manual", approved = true
    var duration: Int { stop-start }
    var valid: Bool {
        (profile != "Performance" || layers.count<=1) && numberValid && keysValid && stackValid && style.safe && !text.trimmingCharacters(in:.whitespacesAndNewlines).isEmpty && text.count <= 2000 &&
        entrance.first >= 0 && entrance.first < entrance.last && entrance.last <= exit.first &&
        exit.first < exit.last && exit.last < duration && (0...1).contains(x) && (0...1).contains(y)
    }
    mutating func fit(_ length: Int) {
        stop = start + length
        let span = max(1,min(14,(length-1)/3))
        entrance.first = 0; entrance.last = span
        exit.first = length-1-span; exit.last = length-1
    }
}
struct Request: Encodable {
    var op: String
    var token: String?
    var track = 0
    var receipt:String?
    var titles: [Draft]?
    var confirmed: Bool?
    var frame: Int?
    var text: String?
    var kind: String?
    var destination: String?
}
struct Reply: Decodable {
    var message, error, image, receipt: String?
    var cues: [Cue]?
    var frame: Int?
}

final class Bridge: @unchecked Sendable {
    private let input = Pipe()
    func cancel() { try? input.fileHandleForWriting.write(contentsOf: Data("cancel\n".utf8)) }
    func call(_ request: Request) throws -> Data {
        let child = Process(), output = Pipe()
        child.executableURL = URL(fileURLWithPath:"/usr/local/bin/python3")
        child.currentDirectoryURL = Bundle.main.resourceURL
        child.arguments = ["-E","-s","-B","-m","typevelle.bridge"]
        child.standardOutput = output
        child.standardError = FileHandle.nullDevice
        child.standardInput = input
        let json = try JSONEncoder().encode(request)
        try child.run()
        try input.fileHandleForWriting.write(contentsOf: json + Data([10]))
        let data = output.fileHandleForReading.readDataToEndOfFile()
        child.waitUntilExit()
        try? input.fileHandleForWriting.close()
        return data
    }
}

@MainActor final class PreviewClock: ObservableObject {
    @Published var frame = 0
}
/// In-progress canvas drag. Kept out of Studio so the inspector and lists
/// don't redraw on every mouse event. Committed to the draft once on release.
@MainActor final class CanvasDrag: ObservableObject {
    @Published var offset = CGSize.zero
    @Published var active = false
    @Published var word: Int?
    func reset() { active=false; word=nil; offset = .zero }
}

@MainActor final class Studio: ObservableObject {
    @Published var context: Context?
    var history=History()
    @Published var searchRequest=0
    @Published var drafts = [Draft()] {
        didSet {history.record(PlanSnapshot(drafts:oldValue,index:index),next:drafts)}
    }
    @Published var index = 0
    @Published var track = 0
    @Published var status = "Connecting to Resolve…"
    @Published var busy = false
    @Published var generating = false
    @Published var compact = false
    let clock=PreviewClock()
    let canvasDrag=CanvasDrag()
    var frame:Int {
        get {clock.frame}
        set {if clock.frame != newValue {clock.frame=newValue}}
    }
    @Published var playing = false
    @Published var sequence = false
    @Published var reference: NSImage?
    @Published var referenceFrame: Int?
    @Published var guides = true
    @Published var snap = true
    @Published var paths = false
    @Published var pixels = false
    @Published var grid = UserDefaults.standard.bool(forKey:"grid") {didSet {UserDefaults.standard.set(grid,forKey:"grid")}}
    @Published var gridDivisions = max(2,UserDefaults.standard.integer(forKey:"gridDivisions") == 0 ? 6:UserDefaults.standard.integer(forKey:"gridDivisions")) {
        didSet {UserDefaults.standard.set(gridDivisions,forKey:"gridDivisions")}
    }
    /// The big-word palette: at most five sRGB colours, all editable.
    @Published var palette:[[Double]] = Studio.loadPalette() {
        didSet {UserDefaults.standard.set(palette,forKey:"bigWordPalette")}
    }
    @Published var zoom = 1.0
    @Published var pan = CGSize.zero
    /// Preview width in points at Fit, measured by the canvas.
    var fitWidth = 1.0
    @Published var search = ""
    @Published var section = "Transcript"
    @Published var side = true
    @Published var inspector = true
    @Published var review = false
    @Published var showIssue=false
    @Published var confirmArchive=false
    @Published var confirmRemoval=false
    var pendingReceipt:String?
    var removalLabel=""
    @Published var editorial=Editorial()
    @Published var wordIndex=0
    @Published var wordScope=false
    @Published var scriptRange:ClosedRange<Int>?
    @Published var newTitleStyle="Stack"
    /// Where Review adds titles: "timeline" (the open timeline) or "copy".
    @Published var destination="timeline"
    /// Timeline key whose drafts survive the next refresh after Typevelle itself edited it.
    var carry:String?
    /// Shown after the refresh that follows adding titles.
    var pendingNote:String?
    @Published var inspectorTab="Text"
    @Published var overlap=12
    @Published var presets=[Preset]()
    @Published var presetName=""
    var worker: Bridge?
    init() {
        let url=Store.folder.appendingPathComponent("Presets.json")
        if let data=try? Data(contentsOf:url), let items=try? Store.library(data) {presets=items}
    }
    var selected: Draft {
        get { drafts[index] }
        set { drafts[index] = newValue }
    }
    var approved: [Draft] { linkedPlan }
    func select(_ i: Int) {
        guard drafts.indices.contains(i) else { return }
        playing = false; wordIndex=0; wordScope=false; index = i; frame = drafts[i].layers.isEmpty ? drafts[i].entrance.last : max(0,drafts[i].exit.first-1)
    }
    func manual(_ cue: Cue? = nil) {
        let lo = context?.start ?? 0, hi = context?.stop ?? 100000
        var item = Draft()
        item.start = cue?.start ?? max(lo,min(context?.playhead ?? lo,hi-4))
        item.fit(min(hi-item.start, cue.map { max(4,$0.stop-$0.start) } ?? 96))
        if let cue {
            item.text = cue.text; item.original = cue.text
            item.sourceCues=[cue];item.precision = cue.precision; item.reason = "Transcript"
        }
        drafts.append(item); select(drafts.count-1)
    }
    func deleteSelected() {
        guard drafts.count > 1 else { status = "Keep one draft or replace its text."; return }
        let old = index; drafts.remove(at:old); select(min(old,drafts.count-1))
    }
    func run(_ op:String, text:String? = nil, kind:String? = nil) {
        guard !busy else { return }
        if studying && op != "read" {status="Refresh Resolve to leave the local study.";return}
        var req = Request(op:op,token:context?.token,track:track)
        if op=="remove" {
            req.receipt=pendingReceipt
            pendingReceipt=nil
            req.confirmed=true
        }
        if op=="generate" { req.titles=approved; req.confirmed=true; req.destination=destination }
        if op=="seek" { req.frame=selected.start }
        req.text=text; req.kind=kind
        busy=true; generating=op=="generate"
        status = generating ? (destination=="copy" ? "Adding titles to a copy of this timeline…" : "Adding titles to this timeline…") : "Reading Resolve…"
        let sent=generating ? Set(approved.map(\.id)) : []
        let inPlace=generating && destination=="timeline"
        let bridge=Bridge(); worker=bridge
        let request = req
        Task {
            defer { busy=false; generating=false; worker=nil }
            do {
                let data = try await Task.detached { try bridge.call(request) }.value
                let decoder=JSONDecoder()
                let reply=try decoder.decode(Reply.self,from:data)
                if let issue=reply.error {
                    status=issue;showIssue=generating || op=="remove"
                    if inPlace {carry=context?.key}
                    return
                }
                if inPlace {
                    // These titles now exist in Resolve. Leave them out of the next
                    // review so they aren't added twice, and keep the plan when the
                    // timeline's fingerprint changes on refresh.
                    for i in drafts.indices where sent.contains(drafts[i].id) {
                        drafts[i].approved=false;drafts[i].reason="Added to Resolve"
                    }
                    carry=context?.key
                    saveDrafts()
                    pendingNote=(reply.message ?? "Added titles").replacingOccurrences(of:" Refresh to inspect.",with:"")
                    DispatchQueue.main.async {self.run("read")}
                    return
                }
                if op=="inspectRemoval",let receipt=reply.receipt,let detail=reply.message {
                    pendingReceipt=receipt;removalLabel=detail;confirmRemoval=true
                    status="Verified Typevelle clip receipt"
                } else if op=="read" {
                    let next=try decoder.decode(Context.self,from:data)
                    let changed=next.token != context?.token
                    if changed {saveDrafts()}
                    let previousCues=context?.cues
                    let previous=context
                    context=next
                    let keep=changed && carry != nil && carry==next.key && previous?.key==next.key &&
                        previous?.fps==next.fps && previous?.start==next.start
                    carry=nil
                    if keep {
                        markPlaced()
                        saveDrafts()
                        status=pendingNote ?? next.warnings.first ?? "Connected · \(next.project)"
                        pendingNote=nil
                        return
                    }
                    if changed {
                        defer {history=History()}
                        playing=false;sequence=false;reference=nil; referenceFrame=nil;scriptRange=nil
                        index=0
                        var item=Draft()
                        item.start=max(next.start,min(next.playhead,next.stop-96))
                        item.fit(max(4,min(96,next.stop-item.start)))
                        item.approved=false
                        if let saved=Store.restore(next) {
                            drafts=saved.drafts.map { old in
                                var item=old
                                item.recoverTiming(from:saved.imported ?? next.cues)
                                return item
                            }
                            editorial=saved.analysis;select(saved.selected)
                            if !selected.layers.isEmpty { frame=max(0,selected.exit.first-1) }
                            if let cues=saved.imported {context?.cues=cues}
                        } else if let url=try? Store.revisions(next).first,
                                  let saved=Store.restoreToken(url.deletingPathExtension().lastPathComponent,in:Store.folder),
                                  case let kept=Store.recover(saved,for:next), !kept.isEmpty {
                            // The timeline was edited in Resolve. Bring the plan back
                            // without approvals, since speech may have moved.
                            editorial=saved.analysis;drafts=kept;select(0);markPlaced()
                            status="Timeline changed in Resolve · kept \(kept.count) titles. Check their timing, then include them again."
                            return
                        } else {
                            editorial=Editorial();drafts=[item]; select(0)
                        }
                    }
                    markPlaced()
                    if !changed,let old=previousCues,["srt","vtt","json"].contains(old.first?.provider ?? "") {context?.cues=old}
                    status=next.warnings.first ?? (next.writable ? "Connected · \(next.project)" : "Read-only project")
                } else if let b64=reply.image, let bytes=Data(base64Encoded:b64), let img=NSImage(data:bytes) {
                    reference=img; referenceFrame=reply.frame; status="Resolve still · frame \(reply.frame ?? 0)"
                } else if let cues=reply.cues {
                    context?.cues=cues; status="Imported \(cues.count) cues"
                } else if let f=reply.frame {
                    context?.playhead=f; status="Resolve playhead · \(f)"
                } else { status=reply.message ?? "Ready" }
            } catch { status="Bridge unavailable. Check local Python and Resolve scripting." }
        }
    }
}
extension Studio {
    /// Titles that match a clip Typevelle placed are shown as added and left out of
    /// reviews, so they're never added twice.
    func markPlaced() {
        guard let placed=context?.placed,!placed.isEmpty else {return}
        // Match on start frame: a title trimmed or extended in Resolve is still the same title.
        let starts=Set(placed.compactMap(\.first))
        for i in drafts.indices where starts.contains(drafts[i].start) && drafts[i].reason != "Added to Resolve" {
            drafts[i].approved=false;drafts[i].reason="Added to Resolve"
        }
    }
}
extension Studio {
    static let paletteLimit=5
    static let defaultPalette:[[Double]]=[[1,1,1],[0.827,0.675,0.486],[0.557,0.663,0.808],[0.831,0.482,0.482]]
    static func loadPalette()->[[Double]] {
        let d=UserDefaults.standard
        if let saved=d.array(forKey:"bigWordPalette") as? [[Double]] {return Array(saved.prefix(paletteLimit))}
        // First run after the change: keep any custom colours from the old list.
        var result=defaultPalette
        for rgb in (d.array(forKey:"bigWordSwatches") as? [[Double]]) ?? [] where result.count<paletteLimit && !result.contains(rgb) {
            result.append(rgb)
        }
        return result
    }
}
