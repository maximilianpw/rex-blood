# 7. Blood's window library is patched

**Choice.** `patches/` changes Blood's `pkg/ui` and `pkg/vt` when they are copied into the workspace. The
patches add what a terminal needs on Linux: complete key events, fractional scaling, font styles, an app ID,
full screen, the primary selection, input methods, and drawing screens with many colours.

**Alternatives.** Write a window host of our own in C; use GTK; wait for Blood.

**Strongest objection.** Every new Blood release can break a patch.

**Why.** Each patch is small, does one thing, and is written so that it can be offered to Blood. A host of our
own would be far more code to keep, and the drawing would still come from `ui`. `nix flake check` applies them
to the pinned version, so a patch that no longer fits fails there and not on someone's desktop. They are
tested on Wayland with Sway and Hyprland. On X11 they were only tried briefly, without a window manager.
