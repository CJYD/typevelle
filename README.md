# Typevelle

Typography in motion.

Phase 0 integration laboratory for macOS and DaVinci Resolve Studio. See [specification](docs/SPECIFICATION.md).

## View the live study

Open **Typevelle — Motion Lab 01** in the local project library. Use
**TYPEVELLE — 9f28d5b6da** on the Edit page. Play from 01:00:01:12.
Select either clip and inspect Text+ in Fusion. The two earlier timelines
preserve experiments. Phrase study intentionally retains evidence of an
unwanted audio ripple. Locked dialogue is the source of the adjacent MP4.

Keep this checkout in place. Resolve references the local synthetic WAV in
`.local/speech.wav`. The native titles themselves need no Python process.
No production application or installer yet.

## Developer commands

From this folder with Python 3.13 and Resolve Studio 21.2.1.7 running on macOS
with external scripting set to Local, run the read-only probe or offline tests.

```sh
python3 -m typevelle.probe
python3 -m unittest discover -v
```

Only in an approved, idle disposable project, **with no unsaved changes**,
`python3 -m typevelle.demo --create-lab-timeline` creates a new timeline,
changes page and playhead and saves the project. Do not interact during the run.
It requires the local lab binding, never tracked in Git. See
[testing](docs/TESTING.md) for reproduction and recovery.
No package install, MCP service, network API or transcription model is required
by these commands. Blackmagic's installed scripting module is loaded at runtime.

[Evidence](docs/RESOLVE_API_RESEARCH.md) · [Architecture](docs/ARCHITECTURE.md) ·
[Performance](docs/PERFORMANCE.md) · [Next work](docs/ROADMAP.md)

[Live task list](TASKS.md)
