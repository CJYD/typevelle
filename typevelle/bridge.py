"""Short-lived local child. Fixed operation names and private JSON pipes."""
from dataclasses import asdict
from hashlib import sha256
import json
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory
from uuid import uuid4
import base64

from .animation import Composition, Stage, Style, Key
from .discovery import ResolveReader, identity, target
from .fusion import compile_stack, require
from .stack import pieces
from .imports import parse
from .jobs import Batch, Journal, guard, inventory, selected_receipt, remove
from .motion import frames, timecode
from .probe import connect

ROOT = Path.home() / "Library/Application Support/Typevelle"


def version(d):
    data = asdict(d)
    del data["playhead"]
    return sha256(json.dumps(data, sort_keys=True, default=str).encode()).hexdigest()


def payload(d, lab):
    return dict(project=d.project_name, name=d.name, token=version(d),
                key=sha256(f"{d.project_id}:{d.uid}".encode()).hexdigest(),
                width=d.width, height=d.height, pixel=d.pixel_aspect,
                fps=float(d.fps), drop=d.drop, start=d.start, stop=d.stop,
                playhead=frames(d.playhead, d.fps), warnings=list(d.warnings), lab=lab,
                tracks=[dict(index=t.index,name=t.name) for t in d.tracks if t.kind=="audio" and t.enabled],
                cues=[dict(asdict(x),group=sha256(x.group.encode()).hexdigest()) for x in d.dialogue])


def composition(row):
    require(isinstance(row, dict), "Invalid plan")
    style = Style(**row["style"])
    return Composition(row["text"], row["start"], row["stop"], row["x"], 1-row["y"],
                       Stage(**row["entrance"]), Stage(**row["exit"]), style, tuple(Key(**k) for k in row.get("keys") or []), row.get("count",False), row.get("quality","Balanced"))


def reference(project):
    with TemporaryDirectory() as temp:
        full, proxy = Path(temp)/"still.png", Path(temp)/"proxy.jpg"
        require(project.ExportCurrentFrameAsStill(str(full)), "Frame unavailable")
        subprocess.run(["/usr/bin/sips", "-Z", "1536", "-s", "format", "jpeg", str(full),
                        "--out", str(proxy)], check=True, stdout=subprocess.DEVNULL, timeout=20)
        return base64.b64encode(proxy.read_bytes()).decode()


def execute(request):
    op = request["op"]
    require(op in ("read","reference","seek","generate","import","inspectRemoval","remove"), "Unknown request")
    app = connect()
    manager = app.GetProjectManager()
    project, t = target(manager)
    ids = project.GetUniqueId(), t.GetUniqueId()
    track = request.get("track", 0)
    require(type(track) is int and 0 <= track <= 4096, "Invalid track")
    d = ResolveReader(app).read({track} if track else None)
    guard(manager, ids)
    require(ids == (d.project_id,d.uid), "Timeline changed")
    binding = Path(__file__).parent.parent/"lab.id"
    lab = (binding.is_file() and binding.read_text().strip() == sha256(d.project_id.encode()).hexdigest() and
           (manager.GetCurrentProjectLibrary() or {}).get("ProjectLibraryType") == "Local")
    if op == "read":
        result=payload(d,lab)
        try:
            catalog=app.Fusion().FontManager.GetFontList()
            result["fonts"]={k:sorted(v) for k,v in catalog.items() if k and v}
        except (AttributeError,TypeError,RuntimeError):
            result["warnings"].append("Fusion font catalog unavailable. Using starter fonts.")
        return result
    require(request["token"] == version(d), "Timeline changed. Refresh before continuing")
    if op == "import":
        return dict(cues=[asdict(x) for x in parse(request["text"],request["kind"],d.fps,d.start,d.stop)])
    if op == "reference":
        before=t.GetCurrentTimecode()
        image = reference(project)
        guard(manager, ids)
        require(before==t.GetCurrentTimecode(),"Playhead moved. Capture again while stopped.")
        return dict(image=image, frame=frames(before, d.fps))
    if op == "seek":
        require(lab,"Seeking is limited to the active lab.")
        f = request["frame"]
        require(type(f) is int and d.start <= f < d.stop, "Outside timeline")
        tc = timecode(f,d.fps,d.drop)
        guard(manager, ids)
        require(t.SetCurrentTimecode(tc) and t.GetCurrentTimecode()==tc, "Seek failed")
        return dict(frame=f)
    if op in ("inspectRemoval","remove"):
        require(lab and not project.IsRenderingInProgress(),"Removal is limited to the idle lab.")
        journal,owned,clip=selected_receipt(manager, ROOT/"Jobs",ids)
        digest=sha256(json.dumps(asdict(owned),sort_keys=True).encode()).hexdigest()
        if op=="inspectRemoval":
            return dict(receipt=digest,message=f"V{owned.lane}, frames {clip.GetStart()}–{clip.GetEnd()-1}")
        require(request.get("confirmed") is True and request.get("receipt")==digest,
                "Selection changed. Nothing removed.")
        remove(manager,owned,journal,confirmed=True)
        return dict(message="Removed the selected title. Refresh to inspect.")
    require(lab and request.get("confirmed") is True and not project.IsRenderingInProgress(),
            "Only confirmed copies in the approved local lab are writable")
    require(d.pixel_aspect=="square" and 1 <= len(request["titles"]) <= 300,
            "Check pixel aspect and title count")
    titles = [composition(x) for x in request["titles"]]
    layers = {id(q): pieces(q, row.get("words") or []) for q,row in zip(titles,request["titles"])}
    fonts = app.Fusion().FontManager.GetFontList()
    require(all(item.style.face in fonts.get(item.style.font,{}) for group in layers.values() for item in group),
            "Missing font or face in Resolve. Choose another style.")
    require(all(d.start <= q.start < q.stop <= d.stop and q.stop-q.start <= 36000 for q in titles),
            "Check plan range")
    require(app.OpenPage("edit"), "Open the Edit page")
    guard(manager,ids)
    require(version(ResolveReader(app).read({track} if track else None)) == version(d), "Stale plan")
    guard(manager,ids)
    name = "TYPEVELLE — Review " + uuid4().hex[:6]
    copy = t.DuplicateTimeline(name)
    require(copy and copy.GetUniqueId()!=d.uid, "Could not create review copy")
    new_ids = d.project_id, copy.GetUniqueId()
    guard(manager,new_ids)
    require(sorted(inventory(copy).values())==sorted(inventory(t).values()), "Unexpected copy contents")
    journal = Journal(ROOT/"Jobs")
    batch = Batch(app,new_ids,journal)
    def render(clip,title):
        compile_stack(clip,layers[id(title)])
    def cancel():
        import select
        return bool(select.select([sys.stdin], [], [], 0)[0]) and sys.stdin.readline().strip()=="cancel"
    try:
        completed = batch.run(titles,render,cancel)
    except Exception as exc:
        n=len(batch.receipts)
        step=f"Inspect title {n+1} before retrying." if n<len(titles) else "Check final timeline state."
        locks=" Check locks on "+", ".join(f"{k} {i}" for k,i in batch.pending_locks)+"." if batch.pending_locks else ""
        raise RuntimeError(f"{name} stopped. Verified {n} of {len(titles)} in review order. {step}{locks} Job {journal.path.name}") from exc
    return dict(message=f"{'Created' if completed else 'Cancelled after'} {len(batch.receipts)} titles on {name}. Refresh to inspect.")


def main():
    try:
        raw = sys.stdin.buffer.readline(12_000_001)
        require(len(raw)<=12_000_000, "Request too large")
        output = execute(json.loads(raw))
    except RuntimeError as exc:
        output = dict(error=str(exc))
    except (ValueError,KeyError,TypeError,AttributeError,IndexError):
        output = dict(error="Invalid plan, transcript or timeline metadata. Check timing and refresh.")
    except Exception:
        output = dict(error="Resolve operation failed. Check the active timeline before retrying.")
    print(json.dumps(output,allow_nan=False))


if __name__=="__main__":
    main()
