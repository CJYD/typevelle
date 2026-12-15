import AppKit

struct PlanSnapshot {
    var drafts:[Draft]
    var index:Int
}
struct History {
    private var past=[PlanSnapshot]()
    private var future=[PlanSnapshot]()
    private var last=0.0
    var restoring=false
    var canUndo:Bool {!past.isEmpty}
    var canRedo:Bool {!future.isEmpty}
    mutating func record(_ old:PlanSnapshot, next:[Draft]) {
        guard !restoring,old.drafts != next else {return}
        let now=ProcessInfo.processInfo.systemUptime
        let structural=old.drafts.count != next.count
        if structural || now-last>0.32 || past.last?.index != old.index {
            past.append(old)
            if past.count>60 {past.removeFirst()}
        }
        last=structural ? 0:now
        future.removeAll()
    }
    mutating func move(_ current:PlanSnapshot,redo:Bool)->PlanSnapshot? {
        last=0
        if redo {
            guard let next=future.popLast() else {return nil}
            past.append(current);return next
        }
        guard let last=past.popLast() else {return nil}
        future.append(current);return last
    }
}

extension Studio {
    func undoDraft(redo:Bool=false) {
        if let editor=NSApp?.keyWindow?.firstResponder as? NSTextView,let manager=editor.undoManager,
           (redo ? manager.canRedo:manager.canUndo) {
            if redo {manager.redo()} else {manager.undo()}
            return
        }
        guard let value=history.move(PlanSnapshot(drafts:drafts,index:index),redo:redo) else {return}
        history.restoring=true;index=0;drafts=value.drafts;select(min(value.index,drafts.count-1))
        history.restoring=false
        status=redo ? "Redid draft edit":"Undid draft edit"
    }
}
