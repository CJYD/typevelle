# Live workflow · Studio 21.2.1.7

Synthetic speech, 1920×1080 at 24000/1001. Launched Typevelle.app against
the approved lab, source timeline Motion 1920x1080 72499. The app received
15 native words and produced three suggestion groups in Captions mode.
Approved two and linked a 12-frame dissolve. Applied Drift at 45° and dragged
the first text to (0.42562,0.34389). Applied Georgia Italic to the second
at (0.5,0.83). Saved Quiet italic. The draft, approvals and timings persisted
across a rebuild. Tested live preview, review sheet and generation on a copy.
The compact workspace retained the second title and typography.

The review copy TYPEVELLE — Review 2d8322 contained V2 [86423,86480)
and V3 [86468,86506). Verified all 95 local poses against the saved UI plan.
Changed and restored StyledText. After closing Typevelle, exported five stills
and a 1080p MP4 in Resolve. First bounds [394,346,1238,408), second
[512,866,1406,946). At offsets 68,73,79 top and bottom luma peaks were
255/0, 139/116 and 0/255. Saved, closed and reloaded the lab project. IDs
and all pose values matched again and second text remained editable.

Independent exit movement tested separately in the eight-motion portrait
study. The reviewed pair uses opacity only during overlap. Additional
acceptance coverage should exercise independent directional exit and exact
timing edits from the app in the same job. No production use clearance.

## Directed word stack follow-up

On the same source, restored the two approvals. Tested word selection,
changed emphasis to LIGHT and FRAME, changed the last label independently,
adjusted exit start to local 45 and aimed the exit at the second position.
The next entrance displayed 285.217472°. Confirmed the review sheet and
generated copy Review cab257 from the app. Compact mode retained selected
word, onset 26 and linked direction. Closed the app. Compared all 418 layer
frames (4×57 + 5×38) against the saved plan, inspected renders at offsets
60, 73 and 98, saved and reopened the lab project and repeated the comparison.
Temporarily edited and restored a native word after reopening. A1 intact.
The original mixed-font test and this directed variant together exercise
the §41 workflow in the controlled lab. These are separate runs. The adjacent
White Stack MP4 is a second layout study with the same two phrases and 315°
travel. The exact reviewed app copy uses 285.217472°.

## Extended motion controls

A 90-frame native 1920×1080 study passed all-frame property readback
for X, Y, scale, rotation, tracking and opacity, including eased X motion,
a static Y offset, entrance drift and exit fade. This checks property
values. The receipt-based menu additionally needs a live selection test.

Six Swift layout fixtures were exported with scripts/test.sh --layouts.
The initial 288-frame plan exceeded the 233-frame fixture and was refused
before insertion. At 38 frames per title Studio verified 570 layer frames
across six letters, comparison, pros and cons, chapter heading, lower third
and a counter. The letter still showed a centered MOTION. The counter uses
a fixed expression with validated integers only, checked on every frame.

## Profiles and removal review

Three consecutive 72-frame 4K titles passed all numeric frame checks.
Readback showed motion blur disabled on Performance and Balanced, enabled
with Quality 4 and ShutterAngle 120 on Cinematic. Selected the middle clip
in Resolve. The Studio menu validated its receipt and showed the correct
V2 range, 86472–86543. Chose Keep. The earlier removal study separately
tested non-ripple deletion and edit protection.

## Right-side study with individual motion

Two new native stacks on a 1920×1080 timeline. The first sits at 72%
of width, 35% from the top. THE drifts over frames 0–5, LIGHT pops over
2–10, CHANGES animates spacing over 10–17 and EVERYTHING enters from the
right over 24–33. All four exit together. The second stack inherits 315°.
All nine layers passed full readback. Inspected the right-side hold at
offset 60. Resolve completed the 131-frame Word Motion MP4 in 1.225 s.

## Packaged bridge · final local pass

Ran the bundled child with its exact application working directory,
Python executable and isolation flags. It read 15 native words from
a new 1920×1080 speech timeline and generated two independently animated
titles on TYPEVELLE — Review b79b49. The source inventory was unchanged.
V2 contained four Text+ nodes over [86423,86480). V3 contained five over
[86468,86523). A1 was unlocked. The PNG exported at offset 60 matched the
standalone Word Motion study byte for byte. The project was saved and
left on that review copy. This pass exercised the packaged bridge from
a harness. Earlier acceptance used the interactive app.

## Word highlighting

A Swift fixture with five synthetic word intervals was compiled into
five native Text+ layers in one 50-frame 1080p lab title. Numeric and
RGB readback passed for all 250 layer frames. Inspected exported frames
10 and 41 showing the accent on “new” and “4K.” respectively. No speech
recognition accuracy is inferred from this fixture. A Swift test also
refuses overlapping cues. A separate fix aligns delayed word motion in
the preview with the word's own entrance instead of the parent's kind.

## Native shading

On two 75-frame 1920×1080 lab titles, read back opacity at every frame
for fill, outline, shadow and background as applicable. Inspected a hollow
Avenir Next Heavy title at offset 22 and a multiline title at 111 with
line spacing 1.2, word spacing 1.3, outline, shadow and blue shading.
PNG outputs at the two fully transparent endpoints were byte-identical.
AppKit approximates these effects in the canvas. Resolve is authoritative.

## Six transition pairs

Exported six pairs with scripts/test.sh --pairs and used those Swift
drafts to generate 12 independent Text+ clips at 1920×1080. All 984
clip frames passed property readback. Cut and sequential fades each used
V2 alone. Crossfade, synchronized travel, match position and paired scale
each used V2 and V3. The Swift match-position test verifies the incoming
origin and outgoing endpoint against the opposite resting positions.
