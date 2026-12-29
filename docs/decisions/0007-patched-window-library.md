# 7. Blood's window library is patched

**Choice.** `patches/` changes Blood's `pkg/ui` and `pkg/vt` when they are copied into the workspace. The patches add
what a terminal needs on Linux, such as complete key events, fractional scaling, font styles, input methods and the
primary selection, and repair faults. `29-mac-host.patch` gives the Mac host the same functions, under the names that the
Linux host has, so that the app has one window service. Each begins with what it does and why.

**Alternatives.** Write a window host of our own in C; use GTK; wait for Blood.

**Strongest objection.** This is the biggest upkeep in the repository: about 13,000 lines, and most of the
changes are in five files of Blood. In the step from Blood 0.0.23 to 0.0.26, most patches of the window and the fonts had to be
merged by hand, one was no longer needed and four became smaller. Blood takes issues and no pull requests from outside, so a patch stays until Blood itself does the same.

**Why.** A host of our own would be far more code to keep, and the drawing would still come from `ui`. `nix flake check`
applies the patches to the pinned version, so one that no longer fits fails there and not on someone's desktop. They are
tested on Wayland with Sway and Hyprland. On X11 they were only tried briefly, without a window manager. The Mac host was tried on one Mac.
