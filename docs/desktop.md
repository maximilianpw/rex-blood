# On your desktop

## Clicking a notification

A click on one of rex-blood's notifications opens the pane it is about. Whether the window comes to the front too is up
to the compositor. Hyprland does it with `misc.focus_on_activate = true`, Sway with
`focus_on_window_activation focus`. rex-blood never asks for the focus by itself.

## A drop-down terminal

The official client's quick terminal is a job for the compositor on Wayland. Give a window an app ID of its own with
`rex-blood --app-id NAME`, and let the compositor show and hide it. Such a window doesn't change the size and the
session that the next ordinary one starts with. In Hyprland's `hyprland.lua`:

```lua
hl.window_rule({
  match = { class = "^rex-blood-drop$" },
  workspace = "special:drop",
  float = true,
  size = "(monitor_w*0.9) (monitor_h*0.55)",
  move = "(monitor_w*0.05) 60",
})
hl.workspace_rule({ workspace = "special:drop", on_created_empty = "rex-blood --app-id rex-blood-drop" })
hl.bind("SUPER + grave", hl.dsp.workspace.toggle_special("drop"))
```

The first press starts it. Later ones hide and show the same window.

In Sway's `config`:

```
exec rex-blood --app-id rex-blood-drop
for_window [app_id="rex-blood-drop"] move scratchpad
bindsym $mod+grave [app_id="rex-blood-drop"] scratchpad show, resize set 90 ppt 55 ppt, move position 5 ppt 40 px
```

## Fonts

The package brings the font of the window and the default one of the terminal. Characters that they lack, such as
Chinese or emoji, come from the fonts installed on your computer. `font.fallbacks` in [config.md](config.md) names the
ones to try first.
