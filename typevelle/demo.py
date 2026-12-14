"""Opt-in integration test. Creates one fresh timeline in the bound local lab."""
import argparse
import json
from pathlib import Path
from time import perf_counter
from uuid import uuid4

from .fusion import animate, require
from .motion import Edit, Title, ndf, plan, rate
from .probe import connect

LOCAL = Path(__file__).resolve().parent.parent / ".local"


def snapshot(timeline):
    return {clip.GetUniqueId(): (kind, track, clip.GetStart(), clip.GetEnd())
            for kind in ("audio", "video", "subtitle")
            for track in range(1, timeline.GetTrackCount(kind)+1)
            for clip in timeline.GetItemListInTrack(kind, track) or []}


def verify(clip, title: Title, track: int):
    require(clip.GetTrackTypeAndIndex() == ["video", track] and
            (clip.GetStart(), clip.GetEnd(), clip.GetDuration()) ==
            (title.start, title.stop, title.stop-title.start), "Placement mismatch")
    comp = clip.GetFusionCompByIndex(1)
    node = comp.GetToolList(False, "TextPlus")[1]
    require(node.StyledText[0] == title.text, "Text mismatch")
    for frame in range(title.stop-title.start):
        def ramp(bounds):
            return max(0, min(1, (frame-bounds[0])/(bounds[1]-bounds[0])))
        point = node.Center[frame]
        alpha = ramp(title.fade)
        require(abs(point[1]-title.x) < 1e-5 and
                abs(point[2]-title.y+.05*(1-ramp(title.rise))) < 1e-5 and
                abs(node.Opacity1[frame]-(alpha if title.incoming else 1-alpha)) < 1e-5,
                f"Animation mismatch at local frame {frame}")


def run():
    binding = json.loads((LOCAL/"lab.json").read_text())
    app = connect()
    manager = app.GetProjectManager()
    project = manager.GetCurrentProject()
    require(app.GetVersionString() == "21.2.1.7" and
            manager.GetCurrentProjectLibrary()["ProjectLibraryType"] == "Local" and
            project and project.GetUniqueId() == binding["project"] and
            not project.IsRenderingInProgress(), "Open the bound idle local lab")
    pool = project.GetMediaPool()
    source, = [x for x in pool.GetRootFolder().GetClipList() if x.GetUniqueId() == binding["source"]]
    transcript = source.GetTranscription()
    fps = rate(source.GetClipProperty("FPS"))
    require(transcript and fps == rate("23.976") and source.GetClipProperty("Start TC") == "00:00:00:00",
            "Expected the original transcribed speech fixture")
    token = uuid4().hex[:10]
    path = LOCAL / f"{token}.jsonl"
    def record(**fields):
        with path.open("a") as file:
            print(json.dumps(fields), file=file)
    require(app.OpenPage("edit") and manager.GetCurrentProject().GetUniqueId() == binding["project"],
            "Project changed")
    timeline = pool.CreateEmptyTimeline("TYPEVELLE — " + token)
    require(timeline, "Timeline creation failed")
    identity = timeline.GetUniqueId()
    record(project=binding["project"], timeline=identity)

    def guard():
        current = manager.GetCurrentProject()
        require(current and current.GetUniqueId() == binding["project"] and
                current.GetCurrentTimeline().GetUniqueId() == identity and
                rate(timeline.GetSetting("timelineFrameRate")) == fps and
                timeline.GetStartTimecode() == "01:00:00:00", "Lab target or timing changed")

    guard()
    require(not snapshot(timeline) and timeline.GetTrackCount("video") == 1, "Unexpected tracks")
    start = timeline.GetStartFrame()
    audio, = pool.AppendToTimeline([dict(mediaPoolItem=source, mediaType=2, trackIndex=1,
                                         startFrame=12, endFrame=215, recordFrame=start+36)])
    edit = Edit(audio.GetSourceStartFrame(), audio.GetSourceEndFrame(), audio.GetStart(), fps, fps)
    require(edit == Edit(12, 215, start+36, fps, fps) and audio.GetEnd() == start+239,
            "Unexpected source mapping")
    titles = plan(transcript, edit)
    guard()
    require(timeline.SetTrackLock("audio", 1, True), "Cannot protect dialogue")
    expected = snapshot(timeline)
    clips = []
    begin = perf_counter()
    for index, title in enumerate(titles, 1):
        guard()
        if index > 1:
            require(timeline.AddTrack("video"), "Track creation failed")
        name = "TYPEVELLE — Titles" + (f" {index:02}" if index > 1 else "")
        require(timeline.SetTrackName("video", index, name) and
                timeline.GetTrackName("video", index) == name, "Track name failed")
        tail = timeline.GetEndFrame()
        tc = ndf(tail, fps)
        require(timeline.SetCurrentTimecode(tc) and timeline.GetCurrentTimecode() == tc,
                "Unable to stage at end")
        guard()
        require(timeline.GetIsTrackLocked("audio", 1) and snapshot(timeline) == expected and
                not timeline.GetItemListInTrack("video", index), "Timeline changed")
        record(track=index, status="inserting", start=title.start, stop=title.stop)
        clip = timeline.InsertFusionTitleIntoTimeline("Text+")
        require(clip, "Insertion uncertain. Inspect lab before proceeding")
        uid = clip.GetUniqueId()
        record(track=index, clip=uid, status="staged")
        guard()
        require(clip.GetStart() == tail and clip.GetMediaPoolItem() is None, "Unexpected title")
        require(clip.SetEnd(tail+title.stop-title.start), "Trim failed")
        guard()
        require(clip.SetPosition(dict(trackIndex=index, startFrame=title.start), False), "Move failed")
        expected[uid] = ("video", index, title.start, title.stop)
        require(snapshot(timeline) == expected, "Collateral edit detected")
        guard()
        animate(clip, title)
        clips.append(clip)
        record(clip=uid, status="animated")
    elapsed = perf_counter()-begin
    for i, (clip, title) in enumerate(zip(clips, titles), 1):
        verify(clip, title, i)
    guard()
    require(snapshot(timeline) == expected and timeline.SetTrackLock("audio", 1, False),
            "Check track state")
    require(timeline.SetCurrentTimecode(ndf(titles[0].start+15, fps)), "Seek failed")
    guard()
    require(manager.SaveProject(), "Lab save failed")
    record(status="verified", generation_seconds=elapsed)
    print(f"Two titles verified. Generation {elapsed:.3f}s. Local manifest {path.name}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--create-lab-timeline", required=True, action="store_true")
    parser.parse_args()
    run()
