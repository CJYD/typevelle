# Typevelle
Read docs/SPECIFICATION.md and docs/ROADMAP.md before changing behavior.
Keep timing and planning pure, typed and independent of the Resolve adapter.
Use official installed APIs only. Check project and timeline IDs before writes.
Never experiment on production timelines. Require approval for disposable tests.
Never infer ownership from track names. Stop on mismatches, report partial
writes and verify actual placement. Never retry uncertain writes or auto-delete.
Keep media, transcripts and identifiers local and out of logs and Git.
No external services or arbitrary preset scripts. Keep idle CPU near 1% or less,
avoid polling and measure real playback separately from generation.
Defer Hybrid Graphite UI until live validation. Preserve keyboard access,
shared compact state and resolution-aware coordinates.
Run unittest discovery and document live evidence separately from mocks.
Update research, performance notes and roadmap with focused commits.

Update TASKS.md with scripts/complete.py TASK EVIDENCE as each milestone passes.
