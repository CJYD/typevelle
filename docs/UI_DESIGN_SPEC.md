# Hybrid Graphite · local prototype

SwiftUI app with a single shared Studio model. Three resizable panels in the
full workspace and a condensed companion layout. Use ⇧⌘M to switch. Canvas
uses a top-left normalized origin with downward Y. The bridge inverts Y for
Fusion. Direction represents travel. 90° moves upward. Safe areas at 5% and
10%. Hold Option while dragging to bypass snapping. Arrow keys on focused
canvas nudge 1 pixel, Shift for 10. F resets zoom and pan. Space plays.

The canvas approximates typography with local macOS fonts. Only captured
reference frames show actual Resolve content. The camera button requests a
single proxy of the current Resolve frame. Seek is a separate explicit action.
The preview follows local title frames. Stage endpoints are inclusive,
record out is exclusive. Pixel fields use timeline dimensions, not proxy size.

Verified in the running app against the square study including reference
capture, drag, timing handle from 14 to 21, inspector readback and return
from compact mode. More work on multi-selection, rotation, arbitrary pixel
aspects, font metrics, small windows, keyboard and accessibility is needed.
