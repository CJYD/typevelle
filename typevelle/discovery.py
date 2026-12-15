"""One read-only, identity-checked snapshot. Never print the private payload."""
from dataclasses import dataclass
from fractions import Fraction
from typing import Protocol

from .motion import Edit, frames, rate


@dataclass(frozen=True)
class Cue:
    text: str
    start: int
    stop: int
    provider: str
    precision: str
    group: str
    speaker: str | None = None
    language: str | None = None

    def __post_init__(self):
        if not self.text.strip() or self.start < 0 or self.stop <= self.start:
            raise ValueError("Invalid cue")


@dataclass(frozen=True)
class Clip:
    uid: str
    start: int
    stop: int
    enabled: bool
    source: str | None
    source_in: int | None
    source_out: int | None
    fps: Fraction | None
    speed: float | None
    links: tuple[str, ...]


@dataclass(frozen=True)
class Track:
    kind: str
    index: int
    name: str
    enabled: bool
    locked: bool
    clips: tuple[Clip, ...]


@dataclass(frozen=True)
class Timeline:
    project_id: str
    project_name: str
    uid: str
    name: str
    width: int
    height: int
    pixel_aspect: str
    fps: Fraction
    drop: bool
    origin: str
    start: int
    stop: int
    playhead: str
    tracks: tuple[Track, ...]
    dialogue: tuple[Cue, ...]
    warnings: tuple[str, ...]


class Reader(Protocol):
    def read(self, selected: set[int] | None = None) -> Timeline: ...


class Unavailable(RuntimeError):
    pass


def map_words(clip: Clip, fps: Fraction, origin: str, data: dict) -> tuple[list[Cue], int]:
    if clip.speed != 100 or not clip.fps or clip.source_in is None or clip.source_out is None:
        raise ValueError("Unsupported speed or source offsets")
    edit = Edit(clip.source_in, clip.source_out, clip.start, clip.fps, fps)
    duration = (edit.source_out-edit.source_in)*fps/edit.source_rate
    if abs(duration-(clip.stop-clip.start)) > Fraction(1, 2):
        raise ValueError("Source and record durations disagree")
    offset = frames(origin, clip.fps)
    result = []
    partial = 0
    for i, segment in enumerate(data["segments"]):
        for word in segment["words"]:
            text = word["text"].strip()
            if text == "(...)":
                continue
            a = frames(word["start"], clip.fps)-offset
            b = frames(word["end"], clip.fps)-offset
            if a < 0 or b < a:
                raise ValueError("Invalid source timing")
            if b == a:
                # Resolve reports some short words (under one frame) with equal
                # start and end labels. Give them their own frame.
                b = a+1
            if b <= edit.source_in or a >= edit.source_out:
                continue
            if a < edit.source_in or b > edit.source_out:
                partial += 1
                continue
            start = edit.map_start(a)
            stop = clip.stop if b == edit.source_out else edit.map_start(b)
            result.append(Cue(text, start, stop, "resolve-native", "word", f"{clip.uid}:{i}",
                              segment.get("speaker"), data.get("language")))
    return result, partial


def target(manager):
    project = manager.GetCurrentProject()
    if not project:
        raise Unavailable("No project")
    timeline = project.GetCurrentTimeline()
    if not timeline:
        raise Unavailable("No active timeline")
    return project, timeline


def identity(manager):
    project, timeline = target(manager)
    return project.GetUniqueId(), timeline.GetUniqueId()


class ResolveReader:
    def __init__(self, app):
        self.app = app

    def read(self, selected: set[int] | None = None) -> Timeline:
        if self.app.GetVersionString() != "21.2.1.7":
            raise Unavailable("Untested Resolve build")
        manager = self.app.GetProjectManager()
        project, t = target(manager)
        ids = project.GetUniqueId(), t.GetUniqueId()
        settings = t.GetSettings()
        fps = rate(settings["timelineFrameRate"])
        tracks, cues, warnings = [], [], []
        media, transcripts = {}, {}
        subtitles = {}
        for kind in ("audio", "video", "subtitle"):
            for index in range(1, t.GetTrackCount(kind)+1):
                enabled = t.GetIsTrackEnabled(kind, index)
                clips = []
                for item in t.GetItemListInTrack(kind, index) or []:
                    src = item.GetMediaPoolItem() if kind != "subtitle" else None
                    key = src.GetUniqueId() if src else None
                    if src and key not in media:
                        try:
                            source_rate = rate(src.GetClipProperty("FPS"))
                        except (ValueError, TypeError):
                            source_rate = None
                        media[key] = source_rate, src.GetClipProperty("Start TC"), src.GetClipProperty("Type")
                    source_rate, origin, category = media.get(key, (None, None, None))
                    clip = Clip(item.GetUniqueId(), item.GetStart(), item.GetEnd(), item.GetClipEnabled(),
                                key, item.GetSourceStartFrame() if src else None,
                                item.GetSourceEndFrame() if src else None, source_rate,
                                (item.GetSpeed() or {}).get("Percentage") if src else None,
                                tuple(x.GetUniqueId() for x in item.GetLinkedItems() or []))
                    clips.append(clip)
                    if kind == "subtitle" and enabled and clip.enabled and item.GetName().strip():
                        subtitles.setdefault(index, []).append(
                            Cue(item.GetName(), clip.start, clip.stop, "resolve-subtitle", "segment", clip.uid))
                    if not enabled or not clip.enabled or kind != "audio" or (
                            selected is not None and index not in selected):
                        continue
                    label = f"A{index} at frame {clip.start}"
                    if not src or category not in ("Audio", "Video + Audio"):
                        warnings.append(label + " · offline or nested source")
                        continue
                    if key not in transcripts:
                        transcripts[key] = src.GetTranscription()
                    if not transcripts[key]:
                        warnings.append(label + " · no source transcription")
                        continue
                    try:
                        words, partial = map_words(clip, fps, origin, transcripts[key])
                    except (ValueError, TypeError, KeyError):
                        warnings.append(label + " · timing could not be verified")
                        continue
                    if partial:
                        warnings.append(label + f" · omitted {partial} cut words")
                    cues.extend(words)
                tracks.append(Track(kind, index, t.GetTrackName(kind, index), enabled,
                                    t.GetIsTrackLocked(kind, index), tuple(clips)))
        if not cues and subtitles:
            cues = subtitles[min(subtitles)]
            if len(subtitles) > 1:
                warnings.append("Using first enabled subtitle track")
        result = Timeline(ids[0], project.GetName(), ids[1], t.GetName(),
                          int(settings["timelineResolutionWidth"]), int(settings["timelineResolutionHeight"]),
                          settings["timelinePixelAspectRatio"], fps, settings["timelineDropFrameTimecode"] == "1",
                          t.GetStartTimecode(), t.GetStartFrame(), t.GetEndFrame(), t.GetCurrentTimecode(),
                          tuple(tracks), tuple(sorted(cues, key=lambda c: c.start)), tuple(warnings))
        if identity(manager) != ids or settings != t.GetSettings():
            raise Unavailable("Timeline changed during discovery")
        return result
