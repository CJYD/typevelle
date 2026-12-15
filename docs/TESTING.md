# Reproduction and recovery

Run the README commands. Offline tests cover NDF, drop labels, invalid
inputs, trimmed boundaries, mixed-rate arithmetic, short motion, phrase
selection, absent projects and repeated source reads.

The live command is intentionally bound to the approved disposable lab.
For a fresh checkout use a new approved local scratch project, 3840×2160
23.976 NDF with one default video track, 01:00:00:00 origin. In a private
fixture directory generate the speech with macOS say using Samantha at 145 wpm.
Use “The light changes everything. Every frame tells a story. Color shapes the
way we remember.” Convert with afconvert -f WAVE -d LEI16@48000, prepend one
second and append three seconds of PCM silence. Import the mono WAV at media
pool root. Run native transcription once if absent. In the checkout create
.local/lab.json with project and source keys containing the Project.GetUniqueId()
and MediaPoolItem.GetUniqueId() values from that lab. Never bind real work.
The current machine already has this fixture. ASR variation can stop the test.

Each invocation creates a separate timeline. Compare recorded IDs in the
local JSONL manifest with current project, timeline and clip IDs. On failure
stop and inspect the scratch timeline and lock state. An inserting entry
without a staged ID is an uncertain write. Do not retry in place or rely on
undo. No auto-cleanup, deletion or rollback. No production writes supported.

For visual checks seek the offsets in RESOLVE_API_RESEARCH.md, export PNG
stills and measure nonblack bounds and peak luma above and below mid-height.
The inspection used Pillow in an isolated temporary environment only.
For persistence save and reopen the lab, compare IDs, run demo.verify for each
title and temporarily change and restore StyledText. The controlled
acceptance results for specification §41 are in ACCEPTANCE.md.
