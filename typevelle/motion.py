"""Timing model for the controlled 23.976 NDF audio fixture."""
from dataclasses import dataclass
from fractions import Fraction
import re


def rate(value) -> Fraction:
    fps = Fraction(str(value))
    if fps <= 0:
        raise ValueError("Invalid rate")
    return {Fraction("23.976"): Fraction(24000, 1001),
            Fraction("29.97"): Fraction(30000, 1001),
            Fraction("59.94"): Fraction(60000, 1001)}.get(fps, fps)


def frames(tc: str, fps: Fraction) -> int:
    if not re.fullmatch(r'\d\d:\d\d:\d\d[:;]\d\d', tc):
        raise ValueError("Bad timecode")
    h, m, s, f = map(int, re.split('[:;]', tc))
    nominal = round(fps)
    if m >= 60 or s >= 60 or f >= nominal or h >= 24:
        raise ValueError("Invalid timecode")
    total = 60*h + m
    result = (total*60+s)*nominal + f
    if ';' in tc:
        if fps not in (rate("29.97"), rate("59.94")):
            raise ValueError("Unsupported drop rate")
        drop = nominal // 15
        if m % 10 and s == 0 and f < drop:
            raise ValueError("Skipped frame label")
        result -= drop*(total-total//10)
    return result


def ndf(frame: int, fps: Fraction) -> str:
    seconds, f = divmod(frame, round(fps))
    minutes, s = divmod(seconds, 60)
    h, m = divmod(minutes, 60)
    if not 0 <= h < 24:
        raise ValueError("Timecode rollover")
    return f"{h:02}:{m:02}:{s:02}:{f:02}"


@dataclass(frozen=True)
class Edit:
    source_in: int
    source_out: int
    record_in: int
    source_rate: Fraction
    record_rate: Fraction

    def map_start(self, source: int) -> int:
        if not self.source_in <= source < self.source_out:
            raise ValueError("Word outside edit")
        return self.record_in + round((source-self.source_in)*self.record_rate/self.source_rate)


@dataclass(frozen=True)
class Title:
    text: str
    start: int
    stop: int
    x: float
    y: float
    rise: tuple[int, int]
    fade: tuple[int, int]
    incoming: bool = False

    def __post_init__(self):
        if not (self.text and 0 < self.x < 1 and .05 < self.y < 1
                and 0 <= self.rise[0] < self.rise[1] < self.stop-self.start
                and 0 <= self.fade[0] < self.fade[1] < self.stop-self.start):
            raise ValueError("Invalid title geometry or timing")


def plan(transcript: dict, edit: Edit) -> tuple[Title, Title]:
    words = [word for seg in transcript["segments"] for word in seg["words"]
             if word["text"].strip() != "(...)"]
    def phrase(first, last):
        group = words[first:last]
        for word in group:
            edit.map_start(frames(word["start"], edit.source_rate))
            if frames(word["end"], edit.source_rate) > edit.source_out:
                raise ValueError("Partial word")
        text = " ".join(w["text"].strip() for w in group).rstrip(",.")
        return text[0].upper()+text[1:], edit.map_start(frames(group[0]["start"], edit.source_rate))
    a, start = phrase(0, 4)
    b, cut = phrase(4, 9)
    if (a.lower(), b.lower()) != ("the light changes everything", "every frame tells a story"):
        raise ValueError("Fixture speech changed. Review transcript before generation.")
    return (Title(a, start, cut+12, .39, .63, (2, 15), (cut-start, cut-start+11)),
            Title(b, cut, cut+56, .62, .37, (0, 11), (0, 11), True))


def timecode(frame: int, fps: Fraction, drop: bool = False) -> str:
    if not drop:
        return ndf(frame, fps)
    if fps not in (rate("29.97"), rate("59.94")) or frame < 0:
        raise ValueError("Invalid drop frame rate or position")
    nominal = round(fps)
    skip = nominal // 15
    short = nominal*60 - skip
    blocks, rest = divmod(frame, 10*short + skip)
    skipped_minutes = 9*blocks + max(0, (rest-skip)//short)
    label = ndf(frame + skipped_minutes*skip, fps)
    return label[:8] + ";" + label[9:]
