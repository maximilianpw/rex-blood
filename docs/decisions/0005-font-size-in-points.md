# 5. Font sizes are typographic points

**Choice.** `font.size` is in points of 1/72 inch, at 96 pixels to the inch, so the default of 14.5 is about
19.3 pixels before the display's scale.

**Alternatives.** Read the number as pixels, as Mac apps in effect do; have a smaller default on Linux.

**Strongest objection.** On a Mac 14.5 points are 14.5 logical pixels, so the same number gives a larger font
here (Neon).

**Why.** Ghostty and other terminals on Linux read a size this way, so a size copied from one of them looks
the same. The setting's description says what a point is, so nobody has to guess.
