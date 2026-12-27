# 8. Defaults that differ from the official client

**Choice.** Shortcuts use Alt where the Mac client uses Cmd, and Ctrl+Alt for Option+Cmd. No default uses Super. The
font, the themes, the compact panes, the vertical tabs and the monochrome tab icons come from the author's own Rex
setup. Agent status is shown on tabs, as well as on sessions.

On a Mac the defaults have the keys of the official client (`rex/keys/defaults.blood`).

**Alternatives.** Ctrl+Shift, as most terminals on Linux do; Super for Cmd.

**Strongest objection.** Alt with a letter already means something in shells and editors: Alt+B, Alt+D and Alt+F move or
delete by words in readline, and the default shortcuts take Alt+D and Alt+F.

**Why.** Super belongs to the window manager on Hyprland and similar desktops, and never reaches a program. Ctrl+Shift
with a letter works, but moves every shortcut of the Mac client to other fingers. A shortcut is given back to the
terminal with an entry in `shortcuts.removals`, and `shortcuts.replace_defaults` drops all of them.

**Font sizes.** `font.size` is in points of 1/72 inch, at 96 pixels to the inch. Ghostty and other terminals on Linux
read a size this way, so one copied from them looks the same. On a Mac 14.5 points are 14.5 logical pixels. Here they
are about 19.3, so the same number gives a larger font. The alternatives were to read the number as pixels, or to have a
smaller default. The setting's description says what a point is.

**Pane headers.** With `panes.headers = "auto"` every pane of a split has a header in both densities. A lone pane has
none, and a floating pane always has one, because it is moved by it. In the official client the density and the headers
are two settings as well, and compact makes the headers lower. Rex Rune has none with compact panes, which leaves more
rows for the terminals. But then nothing says which program or folder a pane belongs to. `panes.headers = "hidden"`
leaves out all but those of floating panes.
