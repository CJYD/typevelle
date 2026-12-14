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
