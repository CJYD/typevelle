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


def inspect(app) -> dict:
    manager = app.GetProjectManager()
    project = manager.GetCurrentProject()
    result = dict(version=app.GetVersionString(), product=app.GetProductName(),
                  library=(manager.GetCurrentProjectLibrary() or {}).get("ProjectLibraryType"),
                  state="no project")
    if not project:
        return result
    timeline = project.GetCurrentTimeline()
    result["state"] = "no timeline"
    if not timeline:
        return result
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
    return result


if __name__ == "__main__":
    print(json.dumps(inspect(connect()), indent=2))
