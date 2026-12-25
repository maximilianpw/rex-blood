# 7. Blood's window library is patched

**Choice.** `patches/` changes Blood's `pkg/ui` and `pkg/vt` when they are copied into the workspace. Its 23 patches add
what a terminal needs on Linux, such as complete key events, fractional scaling, font styles, input methods and the
primary selection, and repair faults. One of them is a fix of Blood's own from a later version. Each begins with what it
does and why.

**Alternatives.** Write a window host of our own in C; use GTK; wait for Blood.

**Strongest objection.** This is the biggest upkeep in the repository: 9,400 lines, and three quarters of the changes
are in five files of Blood. A trial step from Blood 0.0.19 to 0.0.23 had conflicts in 113 places. Blood takes issues and
no pull requests from outside, so a patch stays until Blood itself does the same.

**Why.** A host of our own would be far more code to keep, and the drawing would still come from `ui`. `nix flake check`
applies the patches to the pinned version, so one that no longer fits fails there and not on someone's desktop. They are
tested on Wayland with Sway and Hyprland. On X11 they were only tried briefly, without a window manager.
