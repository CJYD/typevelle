"""Local transcript inputs. Times are relative to the start of the edited timeline."""
from fractions import Fraction
import json
import re

from .discovery import Cue

STAMP = re.compile(r"(?:(\d+):)?([0-5]\d):([0-5]\d)[.,](\d{3})")


def timestamp(raw: str) -> Fraction:
    match = STAMP.fullmatch(raw)
    if not match:
        raise ValueError("Invalid subtitle timestamp")
    h, m, s, ms = match.groups()
    return int(h or 0)*3600 + int(m)*60 + int(s) + Fraction(int(ms), 1000)


def parse(text: str, kind: str, fps: Fraction, start: int, stop: int) -> tuple[Cue, ...]:
    if len(text) > 8_000_000:
        raise ValueError("Transcript too large")
    text = text.lstrip("\ufeff").replace("\r\n", "\n").strip()
    cues = []

    def add(body, a, b, group, speaker=None, language=None):
        first = start+round(a*fps)
        last = start+round(b*fps)
        if (not isinstance(body, str) or a < 0 or last > stop or
                (cues and first < cues[-1].start) or
                any(x is not None and not isinstance(x, str) for x in (speaker, language))):
            raise ValueError("Unordered, invalid or out-of-range cue")
        cues.append(Cue(body.strip(), first, last, kind, "word" if kind == "json" else "segment",
                        group, speaker, language))

    if kind == "json":
        try:
            data = json.loads(text, parse_float=Fraction)
            segments = data["segments"] if "segments" in data else [data]
            for i, seg in enumerate(segments):
                for w in seg["words"]:
                    a, b = w["start"], w["end"]
                    if type(a) not in (Fraction, int) or type(b) not in (Fraction, int):
                        raise ValueError("Expected numeric seconds")
                    add(w["text"], a, b, str(i), seg.get("speaker"), data.get("language"))
        except (KeyError, AttributeError, TypeError, RecursionError) as exc:
            raise ValueError("Invalid word JSON") from exc
    elif kind in ("srt", "vtt"):
        blocks = re.split(r"\n[ \t]*\n+", text)
        if kind == "vtt":
            header = blocks.pop(0)
            if not header.startswith("WEBVTT") or "X-TIMESTAMP-MAP" in header or "-->" in header:
                raise ValueError("Expected standalone WEBVTT")
        for i, block in enumerate(blocks):
            lines = block.splitlines()
            if kind == "vtt" and lines[0].split()[0] in ("NOTE", "STYLE", "REGION"):
                continue
            if "-->" not in lines[0]:
                lines.pop(0)
            if len(lines) < 2 or "-->" not in lines[0]:
                raise ValueError("Expected subtitle timing and body")
            a, b = lines.pop(0).split("-->")
            body = re.sub(r"<[^>]+>", "", "\n".join(lines))
            add(body, timestamp(a.strip()), timestamp(b.strip().split(" ")[0]), str(i))
    else:
        raise ValueError("Unsupported transcript format")
    if not cues:
        raise ValueError("Empty transcript")
    return tuple(cues)
