# Measurements

Apple M3 Max, macOS 27.0.1, Studio 21.2.1.7, warm Edit page, 3840×2160
23.976, one 48 kHz PCM speech source, black canvas, two Text+ → MediaOut
graphs plus modifiers. Maximum two titles visible. One automated run took
0.607 s from track preparation through native animation writes and placement
checks. Excludes ASR, project setup, final frame sweep, save and rendering.
Separate 1080p H.264/AAC preview job on Locked dialogue reported 1.808 s
in Resolve. This is export time, not playback throughput.

No steady worker. CPU, memory, GPU, cache state, interactive latency, preview
fps, playback impact and larger title counts unmeasured. Repeat with footage
and controlled cache state per specification §37 before extrapolating.

## Native workspace measurements

Synthetic 600-second, 1,500-word Swift analysis measured 6.4–8.9 ms in two
unoptimized test runs with repeated text, including segmentation and ranking.
This is a microbenchmark. Real interviews need separate testing.
Full preview initially consumed 83–99% CPU in ps samples. Separated clock
updates from the editor model, skipped duplicate frame publications, used
source-rate playback and enabled compiler optimization. Three one-second
samples now showed 12.3, 12.9 and 13.7% with 165 MB RSS on a 23.976 timeline.
Compact idle sample showed 0.0% CPU, 195 MB RSS. No GPU measurement yet.
Independent 1080p MP4 render took 1.185 s in Resolve with Typevelle closed.

30 sequential native Fade titles took 15.048 s at 1080p, slightly above
the 15 s target. Fresh disposable timeline with a tail audio fixture. This
includes preflight, inventory comparisons, journaling, signature capture
and boundary verification. No background footage during title intervals.

## Lab scale test · 14 December

Same local machine and Studio version. Sequential 44-frame fades starting
every 48 frames at 23.976, one Text+ and MediaOut per clip, one visible at
a time over black, PCM fixture after the last title. Warm Edit page.
Cache uncontrolled. Elapsed wall time includes protection, placement,
motion readback at stage boundaries and ownership receipts. Excludes
timeline setup and final project save. See scripts/benchmark.py.

| Width | Verified | Seconds |
| --- | ---: | ---: |
| 3840 | 10 | 5.056 |
| 1920 | 30 | 15.049 |
| 1920 | 50 | 25.065 |
| 3840 | 100 | 50.064 |
| 1920 | 300 | 150.119 |

A separate run stopped on project change at 160. After the user returned
to the lab we matched all clip IDs and audio against the interrupted job
and restored the audio lock. The 300-title result above used a new timeline.
Python line timing attributed 96.35 s to seeking and confirming the tail,
20.37 s to the staging inventory and 9.06 s to checking the destination.
Skipping a redundant seek when already at the tail took 14.622 s on a
fresh 30-title run. The narrow margin needs repeat testing.
