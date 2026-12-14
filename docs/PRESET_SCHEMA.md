# Local presets

Presets.json in ~/Library/Application Support/Typevelle/ contains schema 2
and an items array. Each preset stores its UUID, name, TypeStyle (font, face,
size normalized to width, RGB triplet, tracking), x and y from top left,
source duration and two Stage records. Legacy schema 1 is defined as bottom-up
Y. Loading converts it to top-down Y. Unknown versions, duplicate identifiers
and invalid timing, position or color data are refused. Stages are scaled by
(duration - 1) when applied. No scripts or expressions.
