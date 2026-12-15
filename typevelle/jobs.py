"""Bounded, append-only generation onto new Typevelle tracks of one timeline."""
from dataclasses import dataclass, asdict
from hashlib import sha256
import json
import os
from pathlib import Path
import re
from tempfile import TemporaryDirectory
from uuid import uuid4

from .discovery import identity, target, Unavailable
from .motion import timecode, rate
from .fusion import require


def allocate(ranges: list[tuple[int, int]]) -> list[int]:
    """Stable minimum lane count for half-open intervals, returned in plan order."""
    ends, lanes = [], [0]*len(ranges)
    for index in sorted(range(len(ranges)), key=lambda i: ranges[i]):
        start, stop = ranges[index]
        if start < 0 or stop <= start:
            raise ValueError("Invalid title bounds")
        lane = next((i for i, end in enumerate(ends) if end <= start), len(ends))
        if lane == len(ends):
            ends.append(stop)
        else:
            ends[lane] = stop
        lanes[index] = lane
    return lanes


def place(ranges: list[tuple[int, int]], reuse: dict[int, list[tuple[int, int]]]) -> list[tuple[str, int]]:
    """Put each title on a reusable track with room, else on a new lane.

    Returns ("track", index) for an existing Typevelle track, or ("new", lane)
    where lanes count new tracks from zero with the fewest lanes possible."""
    busy = {track: sorted(spans) for track, spans in reuse.items()}
    result: list[tuple[str, int] | None] = [None]*len(ranges)
    leftover = []
    for index in sorted(range(len(ranges)), key=lambda i: ranges[i]):
        start, stop = ranges[index]
        if start < 0 or stop <= start:
            raise ValueError("Invalid title bounds")
        track = next((t for t in sorted(busy) if all(stop <= a or start >= b for a, b in busy[t])), None)
        if track is None:
            leftover.append(index)
        else:
            busy[track].append((start, stop))
            result[index] = ("track", track)
    for index, lane in zip(leftover, allocate([ranges[i] for i in leftover])):
        result[index] = ("new", lane)
    return result


def track_name(existing: set[str]) -> str:
    """The first unused name in the TYPEVELLE — Titles series."""
    n = 1
    while True:
        name = "TYPEVELLE — Titles" + (f" {n:02}" if n > 1 else "")
        if name not in existing:
            return name
        n += 1


def inventory(t):
    result = {}
    for kind in ("audio", "video", "subtitle"):
        for track in range(1, t.GetTrackCount(kind)+1):
            for clip in t.GetItemListInTrack(kind, track) or []:
                uid = clip.GetUniqueId()
                require(uid and uid not in result, "Missing or duplicate clip ID")
                result[uid] = (kind, track, clip.GetStart(), clip.GetEnd(), clip.GetClipEnabled())
    return result


def fingerprint(clip) -> str:
    require(clip.GetFusionCompCount() == 1 and not clip.GetMediaPoolItem()
            and not clip.GetLinkedItems(), "Unexpected media or links")
    with TemporaryDirectory() as folder:
        path = Path(folder)/"graph.comp"
        require(clip.ExportFusionComp(str(path), 1), "Cannot verify Fusion graph")
        graph = re.sub(rb"(?m)^\tCurrentTime = [^\n]*\n", b"", path.read_bytes(), count=1)
        # Resolve adds this inspector zoom flag when a title is viewed.
        graph = re.sub(rb"(?m)^\t\t\tCtrlWZoom = (true|false),\n", b"", graph)
    values = [clip.GetPosition(), clip.GetEnd(), clip.GetName(), clip.GetClipEnabled(),
              clip.GetProperty(), clip.GetMarkers(), clip.GetClipColor(), clip.GetFades(),
              clip.GetFlags(), clip.GetFusionCompNameList()]
    return sha256(graph + json.dumps(values, sort_keys=True).encode()).hexdigest()


@dataclass(frozen=True)
class Owned:
    project: str
    timeline: str
    clip: str
    lane: int
    signature: str


class Journal:
    def __init__(self, root: Path):
        root.mkdir(parents=True, exist_ok=True, mode=0o700)
        self.path = root / (uuid4().hex + ".jsonl")
        self.path.touch(mode=0o600, exist_ok=False)

    def log(self, event, **values):
        with self.path.open("a") as out:
            print(json.dumps(dict(event=event, **values)), file=out)
            out.flush()
            os.fsync(out.fileno())


def guard(manager, ids):
    if identity(manager) != ids:
        raise Unavailable("Project or timeline changed")


def remove(manager, owned: Owned, journal: Journal, *, confirmed: bool):
    """Call only with an internal receipt and explicit removal confirmation."""
    require(confirmed, "Removal needs confirmation")
    entries = [json.loads(line) for line in journal.path.read_text().splitlines()]
    require(dict(event="verified", **asdict(owned)) in entries and
            not any(row.get("clip") == owned.clip and row["event"] in ("removing", "removed")
                    for row in entries), "Receipt missing or already used")
    ids = owned.project, owned.timeline
    guard(manager, ids)
    _, t = target(manager)
    require(not t.GetIsTrackLocked("video", owned.lane), "Track locked")
    before = inventory(t)
    matches = [c for c in t.GetItemListInTrack("video", owned.lane) or []
               if c.GetUniqueId() == owned.clip]
    require(len(matches) == 1 and fingerprint(matches[0]) == owned.signature,
            "Missing or edited title. Kept in place")
    journal.log("removing", clip=owned.clip)
    guard(manager, ids)
    require(t.DeleteClips(matches, False), "Removal uncertain. Inspect the timeline")
    del before[owned.clip]
    require(inventory(t) == before, "Could not verify non-ripple removal")
    journal.log("removed", clip=owned.clip)


class Batch:
    def __init__(self, app, ids, journal, reuse=None):
        self.manager = app.GetProjectManager()
        self.ids = ids
        self.journal = journal
        self.receipts = []
        self.started = False
        guard(self.manager, ids)
        _, self.t = target(self.manager)
        self.expected = inventory(self.t)
        self.settings = self.t.GetSettings()
        self.base = self.t.GetTrackCount("video")
        self.reuse = dict(reuse or {})
        self.journal.log("bound", project=ids[0], timeline=ids[1])

    def check(self):
        guard(self.manager, self.ids)
        require(self.settings == self.t.GetSettings(), "Timeline settings changed")
        require(self.expected == inventory(self.t), "Unexpected timeline edit")

    def run(self, titles, render, cancelled=lambda: False):
        require(not self.started, "Batch already attempted")
        self.started = True
        locked = []
        failed = False
        self.pending_locks = []
        try:
            self.check()
            for kind in ("audio", "subtitle"):
                for lane in range(1, self.t.GetTrackCount(kind)+1):
                    if not self.t.GetIsTrackLocked(kind, lane):
                        guard(self.manager, self.ids)
                        self.journal.log("protect", kind=kind, lane=lane)
                        require(self.t.SetTrackLock(kind, lane, True), "Cannot protect dialogue")
                        locked.append((kind, lane))
                        require(self.t.GetIsTrackLocked(kind, lane), "Track lock not confirmed")
            return self._run(titles, render, cancelled)
        except Exception as exc:
            failed = True
            self.journal.log("stopped", verified=len(self.receipts), error=type(exc).__name__)
            raise

        finally:
            for kind, lane in reversed(locked):
                try:
                    guard(self.manager, self.ids)
                    require(self.t.SetTrackLock(kind, lane, False) and not self.t.GetIsTrackLocked(kind, lane),
                            "Check track locks on the timeline")
                    self.journal.log("restored", kind=kind, lane=lane)
                except Exception as exc:
                    self.pending_locks.append((kind,lane))
                    self.journal.log("restore_pending",kind=kind,lane=lane,error=type(exc).__name__)
            if self.pending_locks and not failed:
                raise RuntimeError("Check protected tracks on the timeline")

    def _run(self, titles, render, cancelled):
        t = self.t
        fps = rate(self.settings["timelineFrameRate"])
        drop = self.settings["timelineDropFrameTimecode"] == "1"
        targets = place([(q.start, q.stop) for q in titles], self.reuse)
        names = {t.GetTrackName("video", n) for n in range(1, self.base+1)}
        require(all(t.GetStartFrame() <= q.start < q.stop <= t.GetEndFrame() for q in titles),
                "Title outside timeline")
        original = t.GetCurrentTimecode()
        created = 0
        for i, title in enumerate(titles):
            guard(self.manager, self.ids)
            if cancelled():
                require(t.SetCurrentTimecode(original), "Cannot restore playhead")
                self.journal.log("cancelled", verified=len(self.receipts))
                return False
            kind, slot = targets[i]
            lane = slot if kind == "track" else self.base+1+slot
            while kind == "new" and created <= slot:
                guard(self.manager, self.ids)
                require(t.GetTrackCount("video") == self.base+created and t.AddTrack("video"),
                        "Unable to allocate dedicated video track")
                created += 1
                track = self.base+created
                name = track_name(names)
                names.add(name)
                guard(self.manager, self.ids)
                require(t.GetTrackCount("video") == track and not t.GetItemListInTrack("video", track)
                        and t.SetTrackName("video", track, name), "Track changed")
            guard(self.manager, self.ids)
            tail = t.GetEndFrame()
            tc = timecode(tail, fps, drop)
            if t.GetCurrentTimecode() != tc:
                require(t.SetCurrentTimecode(tc) and t.GetCurrentTimecode() == tc, "Tail unavailable")
            self.journal.log("inserting", index=i, track=lane, start=title.start, stop=title.stop)
            guard(self.manager, self.ids)
            require(t.GetSettings() == self.settings, "Timeline settings changed")
            require(t.GetCurrentTimecode() == tc and t.GetEndFrame() == tail, "Playhead moved")
            clip = t.InsertFusionTitleIntoTimeline("Text+")
            require(clip and clip.GetStart() == tail, "Unexpected insertion. Inspect the timeline")
            uid = clip.GetUniqueId()
            self.journal.log("staged", index=i, clip=uid)
            require(uid and uid not in self.expected and not clip.GetMediaPoolItem(), "Unexpected media")
            guard(self.manager, self.ids)
            after = inventory(t)
            require(after.pop(uid, None) and after == self.expected, "Collateral edit at staging")
            guard(self.manager, self.ids)
            require(clip.SetEnd(tail+title.stop-title.start, False, False), "Trim failed")
            guard(self.manager, self.ids)
            require(not any(c.GetStart() < title.stop and c.GetEnd() > title.start
                            for c in t.GetItemListInTrack("video", lane) or []), "Occupied lane")
            guard(self.manager, self.ids)
            require(clip.SetPosition(dict(trackIndex=lane, startFrame=title.start), False), "Move failed")
            self.expected[uid] = ("video", lane, title.start, title.stop, True)
            guard(self.manager, self.ids)
            require(clip.GetTrackTypeAndIndex()==["video",lane] and clip.GetStart()==title.start
                    and clip.GetEnd()==title.stop and clip.GetDuration()==title.stop-title.start,
                    "Placement mismatch")
            guard(self.manager, self.ids)
            render(clip, title)
            guard(self.manager, self.ids)
            entry = Owned(*self.ids, uid, lane, fingerprint(clip))
            self.receipts.append(entry)
            self.journal.log("verified", **asdict(entry))
        self.check()
        require(t.SetCurrentTimecode(original), "Cannot restore playhead")
        self.journal.log("complete", verified=len(self.receipts))
        return True


def find_receipt(folder: Path, ids: tuple[str,str], uid: str) -> tuple[Journal, Owned]:
    """Look up a recorded, unused receipt. The client cannot supply a filename."""
    candidates = []
    for path in folder.glob("*.jsonl"):
        if not re.fullmatch("[a-f0-9]{32}\\.jsonl", path.name) or path.is_symlink():
            continue
        if path.stat().st_uid != os.getuid() or path.stat().st_mode & 0o077:
            continue
        try:
            with path.open() as file:
                first = json.loads(next(file))
                if first != dict(event="bound",project=ids[0],timeline=ids[1]):
                    continue
                rows = [json.loads(line) for line in file]
        except (OSError, StopIteration, ValueError):
            continue
        if any(row.get("event") in ("removing","removed") and row.get("clip")==uid for row in rows):
            raise RuntimeError("A previous removal was recorded. Inspect the timeline.")
        for row in rows:
            if (row.get("event")=="verified" and row.get("clip")==uid and
                    (row.get("project"),row.get("timeline"))==ids):
                owned=Owned(*ids,uid,row["lane"],row["signature"])
                journal=Journal.__new__(Journal)
                journal.path=path
                candidates.append((journal,owned))
    require(len(candidates)==1, "No unique Typevelle receipt for this clip. Nothing removed.")
    return candidates[0]


def owned_clips(folder: Path, ids: tuple[str,str]) -> set[str]:
    """Clip IDs Typevelle verified on this timeline and hasn't removed, from local receipts."""
    owned, gone = set(), set()
    for path in folder.glob("*.jsonl"):
        if not re.fullmatch("[a-f0-9]{32}\\.jsonl", path.name) or path.is_symlink():
            continue
        if path.stat().st_uid != os.getuid() or path.stat().st_mode & 0o077:
            continue
        try:
            with path.open() as file:
                if json.loads(next(file)) != dict(event="bound",project=ids[0],timeline=ids[1]):
                    continue
                for line in file:
                    row = json.loads(line)
                    if row.get("event") == "verified" and (row.get("project"),row.get("timeline")) == ids:
                        owned.add(row.get("clip"))
                    elif row.get("event") in ("removing","removed"):
                        gone.add(row.get("clip"))
        except (OSError, StopIteration, ValueError):
            continue
    return owned-gone


def selected_receipt(manager, folder, ids):
    guard(manager,ids)
    _, timeline=target(manager)
    selected=timeline.GetSelectedClips() or []
    require(len(selected)==1,"Select exactly one generated title in Resolve.")
    clip=selected[0]
    journal,owned=find_receipt(folder,ids,clip.GetUniqueId())
    require(clip.GetTrackTypeAndIndex()==["video",owned.lane] and fingerprint(clip)==owned.signature,
            "Title changed or moved. Kept in place.")
    return journal,owned,clip
