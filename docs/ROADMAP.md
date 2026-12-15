# Typevelle roadmap

## 2026-12-14 · Phase 0 live milestones

- Read-only SDK probe, source transcription and trimmed placement proven on
  local synthetic audio. See typevelle/probe.py and motion.py.
- One native editable title and overlapping pair proven in Studio. See
  fusion.py, demo.py, tests/test_motion.py and RESOLVE_API_RESEARCH.md.
- Nine tests pass. Reopened lab verified. Two-title warm run 0.607 s.
  ADR 001 provisional. Unlocked insertion can ripple audio. No production use.

## Next session

1. Expand the disposable matrix to linked video/audio, nonzero source TC,
   split/repeated cuts, disabled items, populated subtitles, timeline overrides,
   29.97 DF and 59.94. Reject ambiguous retimes and nested edits.
2. Verify selection and track targeting, guards, cancellation and partial
   failures. Prove safe generated-only removal with manual edit protection.
3. Phase 1 adapter protocols and normalized providers. Phase 2 expand native
   motion, typography and resolution tests. Phases 3–6 canvas, key timing,
   analysis and Hybrid Graphite. Phases 7–9 library, profiling and distribution.
   Maintain specification §41 as the release acceptance workflow.

## Phase 1 · Source mapping

See TASKS.md. Added discovery.py, drop-frame formatter, tests/test_discovery.py.
12 tests passed plus live linked, mixed-rate, portrait settings and DF checks.
Next verify subtitle fallback and ownership guards. Real camera material,
speed ramps, nested media and sample-accurate sync remain unverified.

## Phase 1 · Providers and writes

imports.py, discovery.py, jobs.py and tests now cover subtitle fallback,
word JSON, cancellation, inventory guards, signatures and removal. 19 tests
pass. Live results and limitations in RESOLVE_API_RESEARCH.md. Next implement
phase 2 native easing, independent directed motion and styling.

## Phase 2 · Motion engine

animation.py and fusion.py implement eight native primitives, eleven easing
options, independent stages and mixed type via separate titles. 24 tests
pass, live portrait, square and HD readbacks documented. jobs.py protects
audio against a newly observed fractional tail split. Next build the
native macOS host and bridge. Advanced character styling still pending.

## Phase 3 · Native workspace

desktop/*.swift, scripts/build.sh and typevelle/bridge.py now build and run
the shared macOS workspace. Verified reference capture, canvas and timing
drag and mode switch on the square lab. Build uses local Python 3.13 and
ad hoc signing. No public distribution. Next connect title transitions,
analysis, state storage and live generation review.

## Phases 4–6 · Working desktop prototype

Controls.swift, Editorial.swift, Storage.swift and Studio.swift now include
timeline grips, fading pairs, rule-based analysis, drafts, local presets
and compact mode. scripts/test.sh runs 24 Python tests and Swift checks.
See ACCEPTANCE.md and PERFORMANCE.md for the actual UI-to-Resolve job,
reopening and performance fix. Additional advanced workspace functions and
public distribution remain open. Next complete directed exit acceptance,
library work, benchmarks and local packaging.

## Reference-driven updates and acceptance

desktop/Words.swift, Canvas.swift, Controls.swift, stack.py, bridge.py and
fusion.py implement selective word layout and inherited motion. Live controls
and renders verified in ACCEPTANCE.md. 26 Python tests plus Swift checks pass.
A short stack uses one text layer per editable word inside a single clip.
Default titles remain lightweight. Full performance profiling and installer
work remain. See TASKS.md.

## 0.3.0 · current checkpoint

Earlier next-session sections record the order of development. Use TASKS.md
for current status. Eight built-ins, per-word layout presets, a numeric
counter, five new layouts, six keyframe channels and three quality profiles
are implemented. The private package is built and tested. Performance
measurements and live UI validation continue. The release gates below are
separate from the local MVP.

Open coverage includes complex retimes, nested timelines, mixed cameras,
long real interviews, cache-controlled playback, real footage comparisons,
extended typography effects and cross-version tests. Production writes
remain disabled. Publication requires a separate distribution decision,
signing, notarization, name clearance and license review.

## 0.3.0 · verified handoff

31 Python tests, Swift checks, clean arm64 packaging, staged installation
and reversible removal passed. See ACCEPTANCE.md for the final live
packaged bridge pass. Studio tests covered the registered local disposable
lab only. Source media and job receipts remain local. The 4K transport,
cache-off layered run and reference-frame comparison are in PERFORMANCE.md.

The editable right-side Word Motion study is the latest creative example.
Words.swift, stack.py, Storage.swift and Library.swift now support separate
entrances, persistence, local JSON exchange and collections. Editorial.swift
adds bulk operations and resolves previous travel in chronological order
while preserving review order. History.swift handles draft edits. jobs.py
records pending protection locks after a target change. The current build
is a private prototype. The earlier roadmap entries are historical.

Next validation requires representative interview footage cleared for lab
use, a variable-speed fixture with known word boundaries and an alternate
test installation. Transport timecode alone cannot identify dropped viewer
frames. Public distribution prerequisites are listed in RELEASE.md.
