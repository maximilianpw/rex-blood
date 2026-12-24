# 7. Blood's window library is patched

**Choice.** `patches/` changes Blood's `pkg/ui` and `pkg/vt` when they are copied into the workspace. Its 22
patches add what a terminal needs on Linux, such as complete key events, fractional scaling, font styles, input
methods and the primary selection, and repair faults. Each begins with what it does and why.

**Alternatives.** Write a window host of our own in C; use GTK; wait for Blood.

**Strongest objection.** This is the biggest upkeep in the repository: more than 9,000 lines, most of them in the
same few files of Blood. A trial step from Blood 0.0.19 to 0.0.22 had conflicts in 94 places. Blood takes issues
and no pull requests from outside, so a patch stays until Blood itself does the same.

**Why.** A host of our own would be far more code to keep, and the drawing would still come from `ui`.
`nix flake check` applies the patches to the pinned version, so one that no longer fits fails there and not on
someone's desktop. They are tested on Wayland with Sway and Hyprland. On X11 they were only tried briefly,
without a window manager.
