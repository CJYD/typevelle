# Animation schema

The desktop sends a Draft with record start and exclusive stop, text, style,
normalized top-left x/y and entrance/exit Stage records over a private pipe.
The adapter maps y to 1-y and compiles a Composition. Stage first/last are
inclusive local keys. Distance uses fractions of height, angle uses degrees
counterclockwise from right, curve controls movement and opacity_curve controls
alpha. Supported names live in animation.py. Preview mirrors them in Canvas.swift.
A crossfade writes complementary linear stages and adjusts the outgoing stop.
Subsequent manual edits are independent. No effect expressions are executed.
