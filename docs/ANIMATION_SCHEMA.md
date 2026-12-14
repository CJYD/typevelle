# Animation schema

The desktop sends a Draft with record start and exclusive stop, text, style,
normalized top-left x/y and entrance/exit Stage records over a private pipe.
The adapter maps y to 1-y and compiles a Composition. Stage first/last are
inclusive local keys. Distance uses fractions of height, angle uses degrees
counterclockwise from right, curve controls movement and opacity_curve controls
alpha. Supported names live in animation.py. Preview mirrors them in Canvas.swift.
A crossfade writes complementary linear stages and adjusts the outgoing stop.
Subsequent manual edits are independent. No effect expressions are executed.

## White Stack and direction matching

Reference reviewed visually in the browser on 14 December 2026. Maciek
Sulima's [Your Reels Need THIS](https://www.youtube.com/watch?v=yRsK2JyfMGM)
was the first upload on Videos, dated October 23. At 0:00–0:08 word groups
build around a dominant line in the open space at viewer left. At 3:23 the
emphasis changes in a small editor. The explanation at 3:44–3:50 describes
matching travel, with vertical attention guidance at 4:15–4:29. Browser
frames and the English automatic transcript were used. No source assets,
tool code or presets imported.

The original Typevelle layout measures Avenir Next Heavy with AppKit.
An optional words array contains up to twelve independent labels, each with
a UUID, style, onset in title-local frames, normalized dx/dy relative to
the parent and main flag. Word starts must precede the shared exit. Only
known, exact word boundaries become automatic starts. Segment-only cues
use simultaneous arrival unless adjusted. Earlier plans recover timings
only for an exact source span. Emphasize recomputes offsets and relative
sizes. All layers share an exit and a single timeline clip. Text+ and
Merge nodes scale with independently editable words, so keep stacks short.
Plain titles still use one Text+. The SDK documents no scriptable CLS
selection. Layered Text+ supports timing, different faces and independent
movement without relying on proprietary character-style data.

Follow previous exit resolves the earlier approved draft by record start.
If its exit has movement, the next entrance follows its travel angle. It
retains its own first/last frames, distance, easing and resting position.
Non-directional entrance becomes drift when linked. Editing its direction
or type breaks the link. Aim exit toward next title calculates the vector
between resting positions in display space. Explicitly re-aim after moving
a title. This is plan-local, not detection of arbitrary third-party effects.
