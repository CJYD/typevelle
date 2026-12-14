"""Read-only discovery. Deliberately omit names, dialogue and paths from stdout."""
import json
import sys
from pathlib import Path

SDK = Path("/Library/Application Support/Blackmagic Design/DaVinci Resolve/Developer/Scripting")


def connect():
    sys.path.insert(0, str(SDK / "Modules"))
    import DaVinciResolveScript
    app = DaVinciResolveScript.scriptapp("Resolve")
    if not app:
        raise RuntimeError("Open Resolve Studio and check External scripting > Local")
    return app


def dialogue_sources(timeline):
    """Read audio only. Reuse source metadata across repeated cuts."""
    cache = {}
    for track in range(1, timeline.GetTrackCount("audio")+1):
        if not timeline.GetIsTrackEnabled("audio", track):
            continue
        for clip in timeline.GetItemListInTrack("audio", track) or []:
            source = clip.GetMediaPoolItem()
            if not source:
                continue
            uid = source.GetUniqueId()
            if uid not in cache:
                cache[uid] = (source.GetClipProperty("FPS"), source.GetTranscription() or {})
            fps, data = cache[uid]
            yield dict(source_id=uid, fps=fps, track=track, source_in=clip.GetSourceStartFrame(),
                       source_out=clip.GetSourceEndFrame(), record_in=clip.GetStart(),
                       record_out=clip.GetEnd(), transcript=data)


def inspect(app) -> dict:
    manager = app.GetProjectManager()
    project = manager.GetCurrentProject()
    result = dict(version=app.GetVersionString(), product=app.GetProductName(),
                  library=(manager.GetCurrentProjectLibrary() or {}).get("ProjectLibraryType"),
                  state="no project")
    if not project:
        return result
    if (project.GetTranscribeAudioStatus() or {}).get("JobStatus") in (
            "Initializing", "Analyzing", "Cancelling"):
        return dict(result, state="transcription busy")
    timeline = project.GetCurrentTimeline()
    result["state"] = "no timeline"
    if not timeline:
        return result
    target = (project.GetUniqueId(), timeline.GetUniqueId())
    settings = timeline.GetSetting()
    result.update(state="ready", start=timeline.GetStartFrame(), end=timeline.GetEndFrame(),
                  origin=timeline.GetStartTimecode(), playhead=timeline.GetCurrentTimecode(),
                  settings={k: v for k, v in settings.items() if k in (
                      "timelineResolutionWidth", "timelineResolutionHeight", "timelineFrameRate",
                      "timelinePixelAspectRatio", "timelinePlaybackFrameRate", "useCustomSettings")},
                  tracks={})
    for kind in ("audio", "video", "subtitle"):
        result["tracks"][kind] = [
            dict(count=len(timeline.GetItemListInTrack(kind, i) or []),
                 locked=timeline.GetIsTrackLocked(kind, i),
                 enabled=timeline.GetIsTrackEnabled(kind, i))
            for i in range(1, timeline.GetTrackCount(kind)+1)]
    item = timeline.GetMediaPoolItem()
    if item:
        transcript = item.GetTranscription() or {}
        result["segments"] = len(transcript.get("segments", []))
    sources = {x["source_id"]: x["transcript"] for x in dialogue_sources(timeline)}
    result["audio_sources"] = len(sources)
    result["source_words"] = sum(
        word["text"].strip() != "(...)" for data in sources.values()
        for seg in data.get("segments", []) for word in seg.get("words", []))
    active = manager.GetCurrentProject()
    current = active.GetCurrentTimeline() if active else None
    if not current or (active.GetUniqueId(), current.GetUniqueId()) != target:
        return dict(state="timeline changed")
    return result


if __name__ == "__main__":
    print(json.dumps(inspect(connect()), indent=2))
