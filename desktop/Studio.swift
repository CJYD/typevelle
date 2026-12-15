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
    let lab: Bool
    let tracks: [Track]
    var cues: [Cue]
    var fonts:[String:[String]]?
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
    static let curves = ["linear","in","out","in-out","cubic","quartic","exponential","smoothstep","overshoot","back","spring"]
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
    var entrance = Stage(kind:"drift",first:0,last:14)
    var exit = Stage(kind:"fade",first:80,last:95)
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
    @Published var zoom = 1.0
    @Published var pan = CGSize.zero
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
        playing = false; wordIndex=0; index = i; frame = drafts[i].layers.isEmpty ? drafts[i].entrance.last : max(0,drafts[i].exit.first-1)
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
        if op=="generate" { req.titles=approved; req.confirmed=true }
        if op=="seek" { req.frame=selected.start }
        req.text=text; req.kind=kind
        busy=true; generating=op=="generate"
        status = generating ? "Generating on a review copy…" : "Reading Resolve…"
        let bridge=Bridge(); worker=bridge
        let request = req
        Task {
            defer { busy=false; generating=false; worker=nil }
            do {
                let data = try await Task.detached { try bridge.call(request) }.value
                let decoder=JSONDecoder()
                let reply=try decoder.decode(Reply.self,from:data)
                if let issue=reply.error { status=issue;showIssue=generating || op=="remove";return }
                if op=="inspectRemoval",let receipt=reply.receipt,let detail=reply.message {
                    pendingReceipt=receipt;removalLabel=detail;confirmRemoval=true
                    status="Verified Typevelle clip receipt"
                } else if op=="read" {
                    let next=try decoder.decode(Context.self,from:data)
                    let changed=next.token != context?.token
                    if changed {saveDrafts()}
                    let previousCues=context?.cues
                    context=next
                    if changed {
                        defer {history=History()}
                        playing=false;sequence=false;reference=nil; referenceFrame=nil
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
                        } else {
                            editorial=Editorial();drafts=[item]; select(0)
                        }
                    }
                    if !changed,let old=previousCues,["srt","vtt","json"].contains(old.first?.provider ?? "") {context?.cues=old}
                    status=next.warnings.first ?? (next.lab ? "Connected to the disposable lab" : "Read-only timeline")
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
