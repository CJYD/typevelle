# Typevelle · live task list

Checked tasks have evidence in tests or [the research log](docs/RESOLVE_API_RESEARCH.md).
The first unchecked item is the current priority. [Full requirements](docs/SPECIFICATION.md)

## Phase 0 · Feasibility
- [x] 00 Connect to Studio and verify native transcript, trim and effective resolution
- [x] 01 Render two editable Text+ titles and verify crossfade and persistence

## Phase 1 · Integration
- [x] 10 Test linked A/V, split and repeated edits, disabled media and source offsets in Studio
  - Studio returned four linked pairs. Disabling A1 item 4 left its video enabled. See the linked cuts study.
- [x] 11 Implement typed discovery, timing guards and normalized dialogue mapping
  - ResolveReader returned 14 retained words from the three enabled linked cuts, including the deliberate repeat.
- [x] 12 Verify timeline overrides, fractional rates, drop frame and nonzero source timecode
  - Live portrait override and 29.97/59.94 DF seeks verified. Drop labels round-tripped around all 1,440 minute boundaries.
- [x] 13 Implement subtitle, SRT, VTT and timed JSON fallbacks and test populated tracks
  - Two live subtitle cues matched SRT exactly. SRT, standalone VTT and word JSON parser tests pass.
- [x] 14 Verify safe track allocation, cancellation, failure recovery and owned-only removal
  - Verified V2/V3 allocation over linked cuts, cancellation after two writes, edit refusal, non-ripple removal and interruption recovery on a disposable duplicate.

## Phase 2 · Native motion
- [x] 20 Implement six motion primitives, independent timing, directions and easing
  - Eight native motions passed all 208 frame readbacks on a 1080×1920 timeline. 24 unit tests pass.
- [x] 21 Verify native type controls, mixed styling, crossfades and rendering across aspect ratios
  - Live 1080p mixed-font render, eight portrait stills and square 11-frame dissolve verified. Midpoint luma peaks 127/127.

## Phases 3–4 · Editors
- [x] 30 Build native host, local bridge and resolution-aware composition canvas
  - Built and launched Typevelle.app. Native UI loaded the live square timeline and transcript through a private child process.
- [x] 31 Implement positioning, inspector, snapping, safe areas and reference frame
  - Fetched a Resolve reference still, dragged to X 0.3822 Y 0.3564 and confirmed inspector readback and compact mode retention.
- [x] 40 Build animation timeline, timing handles, transitions and playback
  - Timing handle adjustment, 12-frame paired crossfade and live local playback verified.

## Phases 5–6 · Editorial workflow
- [x] 50 Implement phrase ranking, density controls and reviewable plans
  - Ranked synthetic 10-minute transcript locally. Generated three live proposals and approved two in the app.
- [x] 60 Integrate Hybrid Graphite full and compact workspaces, shortcuts and accessibility
  - Full and compact UI, keyboard switching, AX controls and shared settings verified. Full assistive technology audit pending.
- [x] 61 Implement project state, preset validation, saving and migration
  - Four drafts and approvals survived relaunch. Saved Quiet italic locally. Tested schema migration and corrupt-style rejection.
- [x] 63 Review the latest Maciek Sulima video and verify word-by-word controls
  - Reviewed Maciek Sulima’s opening 10 seconds and tutorial. Live White Stack edited individual text, size hierarchy and speech onset inside one clip per phrase.
- [x] 64 Automatically carry exit travel into the following entrance with manual override
  - The app calculated 285.217° between resting positions. The next entrance inherited the exit. Verified all layer frames and tested manual opt-out.
- [x] 62 Run the full live acceptance workflow in specification §41
  - Completed the live lab workflow over two passes. Both review copies rendered with the app closed and remained editable after project reload. See docs/ACCEPTANCE.md.

## Phases 7–9 · Library, performance and distribution
- [x] 70 Expand typography, layouts, motion presets and keyframe controls
  - Eight starter presets and six editable channels. All 90 frames of a native keyframe study passed readback.
- [x] 71 Verify character animation, animated numbers and multi-part editorial layouts
  - Tested all six Swift fixtures in Studio, including 570 layer frames and a visual check of staggered letters.
- [x] 72 Preserve individual word styles and timing in reusable presets
  - Swift round trip restored per-element styles, offsets, onsets and custom keys, kept new wording, refused mismatched layer counts.
- [x] 73 Verify selected-title receipt lookup and confirmation in Studio
  - Selected Test Balanced in the 4K lab. Studio menu verified its receipt and showed V2 frames 86472–86543. Chose Keep.
- [x] 74 Test draft undo, redo, search and keyboard navigation
  - In the live workspace redo restored two drafts, undo restored one, Tab reached the canvas and Command-F moved focus back to search.
- [x] 75 Implement quality controls and complexity warnings
  - Three 4K titles passed all-frame checks. Cinematic enabled native blur with quality 4 and 120° shutter. Changing profiles requires renewed inclusion.
- [x] 76 Document generation scale and interrupted job recovery
  - 300 titles verified after an interrupted trial. A fresh 30-title run took 14.622 seconds. See docs/PERFORMANCE.md.
- [x] 80 Profile startup, idle, analysis, previews, generation and Resolve playback
  - Recorded startup, idle, preview CPU, analysis, generation and 4K transport. All three states advanced at 23.98 timeline frames/s. Display drops remain unmeasured.
- [x] 90 Build and test local packaging, install, uninstall and compatibility documentation
  - arm64 ZIP passed archive and ad hoc signature checks, staged installation, offline study and reversible removal. See docs/INSTALL.md.
- [x] 91 Review public release readiness, signing, notarization, licensing and name clearance
  - Private release review in docs/RELEASE.md. No Developer ID Application identity. Public release gates remain open below.

## Additional coverage and distribution gates
- [x] 77 Recover prior revisions on the same timeline as unapproved drafts and clear stale cache separately
  - Isolated Swift recovery tests rejected a different timeline, removed approvals and preserved unrelated files during archival.
- [x] 78 Harden interruption reporting and protect against stale timeline actions
  - Guarded additional writes and seek, report unverified title index and pending locks, preserve failing exception. Simulated project switch passed.
- [x] 81 Compare preview CPU with a reference still enabled and disabled
  - Four samples per state on 4K. Preview CPU 14.5–14.9% without a still and 12.8–14.8% with a still.
- [ ] 82 Measure viewer drops, GPU and controlled-cache performance on representative footage
- [ ] 83 Validate complex retimes, nested timelines, long interviews and alternate installations
- [ ] 92 Obtain publisher identity, sign and notarize a public build
- [ ] 93 Complete name clearance, public license and production release approval

## Reference and library refinements
- [x] 84 Give each word its own entrance style, duration, easing and travel override
  - All nine layers passed native readback, including four different word entrances. See Typevelle-Word-Motion.mp4.
- [x] 85 Add portable preset libraries, favorites and collection filters
  - Swift library round trip preserved collection and favorite flags and skipped duplicate IDs. Final staged package passed.
- [x] 86 Confirm retimed and compound source rejection in Resolve
  - 15 original words, zero after 150% speed and zero inside an audio compound. Distinct warnings verified.
- [x] 87 Run a cache-off GPU test with two stacks over linked synthetic H.264
  - Recorded a separate GPU sampler and the playback endpoint in docs/PERFORMANCE.md. Viewer drop telemetry unavailable.
- [x] 88 Bulk-edit reviewed drafts and verify linked motion at 300-title scale
  - 300 reverse-ordered titles resolved in 0.50 ms in Swift. Bulk copy preserved the source and cleared approvals on changed drafts.

## Specification audit · editing and generation
- [x] 100 Use exact spoken intervals to highlight active caption words in preview and native Text+
  - Verified 250 native layer frames and inspected the two-line caption in Studio at offsets 10 and 41.
- [x] 101 Add timeline range, duration limits, line count, motion intensity and manual transcript selection
  - Swift tests verified exclusive ranges, line wrapping, duration constraints, manual phrase selection, and motion amplitude.
- [x] 102 Export review plans with source, ranking evidence, transitions and relative destination tracks
  - Exported Swift study JSON matched the actual Python lane allocator. Both titles carried source timing and ranking metadata, with a 12-frame overlap.
- [x] 103 Populate font selectors from the installed Fusion catalog and warn on missing styles
  - Read 342 Fusion font families. Swift checks validated missing styles for whole titles and layered words.
- [ ] 104 Verify the revised application, staged package and bundled bridge
- [x] 105 Expand coordinated transitions beyond crossfades and directional inheritance
  - Verified 12 native titles, 984 frames and one versus two video lanes for six different transitions.
- [x] 106 Extend native typography with outlines, shadows, line spacing and case controls
  - Two lab titles passed full frame readback and visual checks, including outline-only, multiline spacing, shadow, background and endpoint fades. Swift controls include case conversion.
- [x] 107 Support seconds and timecode entry for clip and local motion timing, including drop-frame labels
  - Swift round trips covered 29.97 and 59.94 drop-frame labels around all 1440 minute boundaries and 23.976 fractional seconds.
