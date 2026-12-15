# Resolve integration evidence · 14 December 2026

All live observations apply to **DaVinci Resolve Studio 21.2.1.7** on Apple
M3 Max, macOS 27.0.1 (26A434). Free edition and earlier versions untested.
External scripting configured on this machine worked without preference edits.
Studio is the tested baseline. The installed SDK expressly requires Studio for
SetTranscription and Workflow Integrations. No transcription was written by hand.

## Local sources

- /Applications/DaVinci Resolve/DaVinci Resolve.app has a Blackmagic Developer ID signature, no App Store receipt observed. Exact installer provenance unknown.
- Under /Library/Application Support/Blackmagic Design/DaVinci Resolve/Developer/ consult Scripting/README.md (16 Nov 2026), DaVinciResolveScript.pyi, CHANGELOG.md (27 Nov), Examples, Modules/DaVinciResolveScript.py, Workflow Integrations/README.txt and Fusion/FusionTools.md and FusionToolReference.md.
- Lua 5.1 and Python examples installed. Tested system-accessible Python 3.13.5. RESOLVE_SCRIPT_API, RESOLVE_SCRIPT_LIB and PYTHONPATH unset. Added SDK Modules to process path. SDK found Contents/Libraries/Fusion/fusionscript.so itself.
- System Workflow Integration Plugins directory present. Nine existing .setting files found under ~/Library/Application Support/Blackmagic Design/DaVinci Resolve/Fusion/Templates/Edit/Titles/. None changed or copied.
- Resolve MCP provided launch, status, release history, recipes, script execution, images and timeline inspection. Used launch, status, history and documentation. Actual integration ran directly through the SDK.
- External leads in specification §45 were secondary. The [transcription mirror](https://wheheohu.github.io/bmd_doc/ResolveAPI/21.1.2/resolve_settings/Transcription) targets an earlier release. Channel footage could not be inspected reliably. No channel-specific visual claims or borrowed code.

## Capability matrix

Evidence refers to this Studio build only. Live means observed on the disposable fixture.
Doc means present in installed documentation without live confirmation.

| Capability | Status and evidence | Limit or fallback |
|---|---|---|
| Connect, version, project, timeline, unique IDs | Live probe and reopened lab, initial empty Untitled Project | Busy transcription can return None for library lookup. Wait for completion |
| Effective settings | Live Timeline.GetSetting 3840×2160, square, 23.976. TextPlus Width and Height and exported still agree | Project default width also 3840. Test overrides and anamorphic separately |
| Tracks, names, locks, enable state, clips | Live audio/video enumeration and V2 addition, naming, A1 lock and unlock | Subtitle count zero. Populated subtitle text and timing pending |
| Source offsets | Live A1 GetSourceStartFrame 12, GetSourceEndFrame 215, GetSourceStartTime 0.5005 s | Only zero-origin unretimed WAV verified |
| Native source transcript | Live GetTranscription initially None, TranscribeAudio(False) then en, segments, words, silence (...) and NDF start/end strings | Speaker identity unverified. No invented word boundaries |
| Timeline transcript | GetMediaPoolItem().GetTranscription() returned None on this edit | Read source and intersect with retained edit. Existing subtitle and JSON/SRT/VTT providers pending |
| Playhead and reference frame | Live SetCurrentTimecode and GetCurrentTimecode, Project.ExportCurrentFrameAsStill PNG | Seek changes visible state. No continuous preview |
| AppendToTimeline | Live explicit audio track 1, source [12,215), record [86436,86639) | Native Text+ returned no media pool item. Cannot directly append that object |
| InsertFusionTitleIntoTimeline | Live Text+ at playhead, initially 120 frames on V1 | Name-only signature. Locked V1 returned None even with empty V2. Unlocked A1 rippled on direct insertion |
| Duration and destination | Live SetEnd exclusive then SetPosition with trackIndex, startFrame and linked moves off. Read back GetStart, GetEnd, GetDuration and track | Stage at tail only in lab. Never assume target track selection |
| Native graph | Live GetFusionCompByIndex(1), TextPlus → MediaOut, Center XYPath, Opacity1 BezierSpline, Size and StyledText | Default Open Sans Semibold. Other font availability untested |
| Persistence | Live SaveProject, CloseProject, LoadProject, unchanged IDs, changed and restored both strings, per-frame checks repeated | Inspector interaction and restart on another Mac pending |
| Safe deletion | DeleteClips documented only | Disabled until clip identity, manual edits and recovery verified |
| Reusable template installation | Local templates and developer notes present | Unverified. Built-in Text+ sufficed |

## Frame evidence

All intervals are half-open. At 24000/1001 NDF, frame labels count 24 per
nominal second. The timeline starts at 01:00:00:00 = 86400. Dialogue starts at
86436 with 12 source frames removed. Source word starts 23 and 68 therefore map
to 86447 and 86492. This proves placement against Resolve's reported timestamps,
not acoustic accuracy. Word end semantics need further testing.

| Clip | Record frames | Local motion | Resting Fusion center |
|---|---|---|---|
| V1 The light changes everything | [86447,86504) | Rise 2–15, hold through 45, opacity 1→0 at 45–56 | (0.39, 0.63) |
| V2 Every frame tells a story | [86492,86548) | Rise and opacity 0→1 at 0–11 | (0.62, 0.37) |

Fusion Y increases upward. V1 glyph bounds moved from y=868…963 to 760…855,
exactly 0.05 × 2160. Its horizontal midpoint was 1497.5 versus anchor 1497.6.
Glyph centers need not equal anchors. At timeline offsets 92, 96, 98 and 103,
upper/lower peak 8-bit intensities measured 255/0, 162/93, 116/139 and 0/255.
These samples came from actual 4K stills on Locked dialogue. The automated
repeat additionally checked all 113 frame values via Fusion before and after reopening.

**Critical failure reproduced once.** Inserting at 86447 on the unlocked
scratch edit split A1 into [86436,86447) and [86567,86759). Trimming the
title did not repair audio. Locked A1 stayed intact. The repeat staged both
titles at the tail with A1 locked and compared the complete clip ID/range map
after each move. More track configurations must be tested before general use.

## Linked cuts study

Imported a local copy of the prior 1080p MP4 into the approved lab. Native
ASR reported word timecodes starting at 01:00:02:00, relative to media TC
01:00:00:00. GetSourceStartFrame instead returned zero-based offsets.
GetSourceStartTime included the timecode origin. Subtract the media TC once
from ASR labels before applying the frame trim.

Four AppendToTimeline mappings produced four video items and four linked
audio items. Source ranges [92,131), [40,92), [92,131), [131,195) mapped to
record offsets 10, 55, 125 and 180 at 23.976. Disabling the fourth audio
item left its video enabled. Read A1 only for dialogue. The timeline-level
transcript was empty. All clip speeds reported Percentage 100.

## Timeline overrides and drop frame

SetSettings with useCustomSettings applied 1080×1920 but returned False on
frame rate. A failed call can make partial changes. Verified 29.97 and 59.94
DF using FCPXML ImportTimelineFromFile with setProjectSettings=False. Project
remained at 23.976. Initial imported media references were offline. Explicitly
appending the linked asset at 1800/3600 produced 120/240 record frames from
source [40,136). Seek returned 00:01:00;02 and 00:01:00;04. First word
mapped to 1810/3620, with offline and partial-word warnings. ResolveReader
returned 14 words on the linked cuts including the intentional repeat.
These checks verify metadata and mapping math, not sample-accurate lip sync.
GetSpeed and duration checks cannot exclude every compensating speed ramp.

## Subtitle fallback

ImportMedia and AppendToTimeline accepted an original two-cue SRT on a fresh
empty timeline. Both GetName strings and ranges [86424,86460), [86472,86520)
matched local parsing. ResolveReader uses the first enabled subtitle track
only when no native words survived. Never invokes subtitle creation.
Standalone VTT and SRT keep segment precision. Word JSON accepts words at
root or under segments, with text and numeric start/end seconds relative to
the timeline beginning. No offset guessing. See tests/test_imports.py.

## Writes on a duplicate

DuplicateTimeline switched the active timeline. Batch staged Text+ at the
exclusive tail above an unlocked linked edit and moved overlapping titles to
new V2/V3 lanes. Eight underlying clip IDs, boundaries and enabled states
were preserved. Cancellation stopped a three-item batch after two, reusing V4.
Changed one StyledText manually through the SDK. Removal refused it and
deleted only the unedited sibling with DeleteClips([clip], False). A separate
injected interruption after one verified write produced a stopped entry.
Explicitly removing that item restored the complete pre-job inventory.

Fusion exports can change CurrentTime and CtrlWZoom on viewing. Exclude those
display properties from the graph digest. Other differences fail closed.
The digest also covers basic edit properties, markers, flags, fades and clip
identity. It cannot prove absence of all external effects or grade edits.
Require explicit confirmation and use trusted local receipts only. No automatic
rollback or retry. Refuse production writes. A failed insertion can leave a
staged item or an empty track. Never delete by track name.

## Motion and track safety

Untrimmed 48 kHz speech exposed a subframe hazard at the nominal timeline
end. Resolve split out an extra zero-integer-frame fragment 120 frames later.
Inventory checks stopped the disposable test. Batch now temporarily locks
unlocked audio and subtitle tracks, records lock state changes, checks
inventory immediately after staging and restores those locks in finally.
If target identity changes no further writes are allowed. Check the job
journal and copied timeline before continuing. Fresh portrait test retained
one audio item with its original unlocked state.

Eight portrait 1080×1920 Text+ clips used fade, slide, drift, scale, pop,
tracking, write-on and turn. Every one of 208 local frames matched planned
X, Y, opacity, size, tracking, write-on and angle input values. Readback
tolerance 1e-5. Native interpolation used between collinear samples.

Eight exported portrait stills contained visible glyphs. A separate
1920×1080 pair used Open Sans Semibold with warm RGB (0.85,0.62,0.3)
and Georgia Italic on independent editable layers. Inspected the actual
Resolve still. A 1080×1080 crossfade produced top/bottom luma peaks of
255/0, 127/127 and 0/255 at offsets 60,65,70. Font files are not bundled.

## Retime and compound rejection

On fresh HD lab timelines the source yielded 15 words at normal speed.
TimelineItem.SetSpeed at 150% without ripple succeeded, GetSpeed returned
150 and discovery withheld all 15 words with a timing warning. A separate
audio-only CreateCompoundClip succeeded and discovery returned zero words
with a nested-source warning. These cases demonstrate refusal. Accurate
variable ramp mapping and nested traversal are still open.
