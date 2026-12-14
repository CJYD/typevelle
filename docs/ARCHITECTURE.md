# Phase 0 architecture

[ADR 001](decisions/001-host.md) describes the host decision.
The read-only probe owns SDK discovery and redacted snapshots. motion.py uses
fractions, integer frames and immutable edits and titles. It knows nothing
about Resolve. fusion.py writes graph inputs. demo.py owns the lab-only write
sequence, manifest and readback. The process terminates after each command.

Timecode is a label. Source frame is relative to the fixture media origin.
Record frames include timeline start. Clip-local frames subtract record in.
Starts are inclusive, stops exclusive, spline endpoint keys inclusive.
Mixed-rate test math rounds each absolute displacement to nearest, ties even.
The live demo rejects rates outside the single validated case.

Next isolate adapter protocols, identity snapshots, transcript providers and
immutable reviewed plans before introducing the native UI. See specification
§7 for the remaining module boundaries.
