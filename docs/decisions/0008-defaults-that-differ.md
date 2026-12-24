# 8. Defaults that differ from the official client

**Choice.** Shortcuts use Alt where the Mac client uses Cmd, and Ctrl+Alt for Option+Cmd. No default uses
Super. The font, the themes, the compact panes, the vertical tabs and the monochrome tab icons come from the
author's own Rex setup. Agent status is shown on tabs, as well as on sessions.

**Alternatives.** Ctrl+Shift, as most terminals on Linux do; Super for Cmd.

**Strongest objection.** Alt with a letter already means something in shells and editors: Alt+B, Alt+D and
Alt+F move or delete by words in readline, and the default shortcuts take them.

**Why.** Super belongs to the window manager on Hyprland and similar desktops, and never reaches a program.
Ctrl+Shift with a letter works, but moves every shortcut of the Mac client to other fingers. A shortcut is
given back to the terminal with an entry in `shortcuts.removals`, and `shortcuts.replace_defaults` drops all
of them.
