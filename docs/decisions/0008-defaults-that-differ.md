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

**Font sizes.** `font.size` follows the platform. On Linux we use 96 pixels per inch, as Ghostty does. On macOS we use
logical points, as the official Rex client does. See [font sizes](../config.md#settings).

**Shape of the tabs.** The official client draws the current row of its sidebar as a pill. Here rows, tabs and the tiles
behind their icons use continuous corners so that the ends are flatter.

**Pane headers.** By default even a lone pane has a header so you can see its program and folder. Compact density
shortens the header rather than hiding it. To leave more rows for the terminal, set
[`panes.headers`](../config.md#panes) to `"auto"` or `"hidden"`.
