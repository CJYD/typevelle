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

## 4K playback · local transport

On the M3 Max, the same 3840×2160 23.976 Edit timeline ran with a
48 kHz PCM speech fixture, black background and three successive 72-frame
Text+ clips. Each had one Text+ and MediaOut with drift and fade, one
visible at once. The last had native motion blur. Viewer zoom 53 percent.
Cache state uncontrolled. Used the transport keyboard shortcut after a
button attempt yielded no movement. Sampled GetCurrentTimecode with a
monotonic clock over offsets 6–211. One run per state.

| State | Samples in range | Timeline frames per wall second |
| --- | ---: | ---: |
| Full idle | 36 | 23.98 |
| Compact idle | 38 | 23.98 |
| Closed | 37 | 23.98 |

This measures timeline advancement and cannot detect dropped display
frames. No camera footage, GPU profiling or controlled cache comparison.
Process samples with the full window idle showed Typevelle 0.0% CPU
and 176416 KiB RSS, Resolve 12.8% and 3679648 KiB RSS after playback.
Closed baseline after playback showed Resolve 13.4% and 3677568 KiB RSS.
One warm process launch through exit of its initial read child took
0.795 s, excluding final UI publication. No model loaded.

## Reference still overhead

Same 4K lab timeline, full workspace, one 96-frame local title looping
at timeline rate. Four one-second ps samples per condition. Without a
still the app used 14.8, 14.5, 14.9 and 14.5% CPU, 168192–168256 KiB RSS.
With a Resolve reference captured at frame 86430 it used 14.3, 14.8, 12.8
and 13.9% CPU, 169104–169376 KiB RSS. The small sample shows no obvious
CPU increase. The image is a static proxy. No inference about GPU cost.

## Layered 4K run with cache off

The lab reported perfRenderCacheMode none. A 239-frame 3840×2160
23.976 timeline used the local 1920×1080 H.264 High L4.0 synthetic linked
fixture with two overlapping native word stacks. During overlap there
were nine Text+ nodes, seven merges and two MediaOuts plus modifiers.
Typevelle was closed. SDK polling blocked during playback, returning
offset 0 then 239 after 10.14 seconds. Timing within the clip is inferred.
A separate process sampled IOAccelerator Device Utilization via ioreg
about every 0.24 s. Median whole-system GPU was 51.5% before playback
(16 samples), 55% during approximate seconds 1–5 (17), 55% in the
footage-only tail (18) and 53.5% afterward (16). These readings include
all other software. No inference about individual presented frames or
camera footage performance is possible from these counters.
