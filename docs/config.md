# Configuration

rex-blood has two files and two directories of themes.

| File | Who writes it | What is in it |
|---|---|---|
| `$XDG_CONFIG_HOME/rex-blood/config.toml` (usually `~/.config/rex-blood/config.toml`) | You, or Nix | Your settings, hosts and shortcuts. rex-blood only reads it, so it can be read-only. |
| `$XDG_STATE_HOME/rex-blood/state.toml` (usually `~/.local/state/rex-blood/state.toml`) | rex-blood | The window size, recent sessions, the paths you inserted, folded hosts and sessions, the order of the hosts, those you disconnected, tabs you muted, whether the bar and the activity view are on and how that is sorted, hosts you added in the app, and settings and shortcuts you changed in the app. |
| `$XDG_CONFIG_HOME/rex-blood/themes/` | You, or Nix | [Themes of your own](#themes-of-your-own), one in each file. |
| `$XDG_DATA_HOME/rex-blood/themes/` (usually `~/.local/share/rex-blood/themes/`) | rex-blood | Themes that you imported in the app. |

A setting in `config.toml` always wins, and the app can't change it. So leave out what you want to change
in the app and have remembered, such as `sidebar.open`. Hosts and shortcuts of both files count.

All of them are optional. [`examples/config.toml`](examples/config.toml) has every setting in it.

## When something is wrong

A setting with a mistake keeps the value it had before, and everything else in the file applies. When you
change the file while rex-blood runs, that is the value in use, also when you chose it in the app. When
rex-blood starts, it is what you chose in the app, or else the default. Either way the setting still counts as
one of the file's, so the app doesn't change it. rex-blood says where the mistake is:

```
config.toml:2:8: font.size: Use a number from 8 to 48.
config.toml:5:1: pane_density: There is no such setting. Did you mean panes.density?
config.toml:9:24: shortcuts.bindings[0].args.index: Use a whole number from 1, or -1 for the last tab.
```

- A host or a shortcut with a mistake is left out whole. If you made the mistake while rex-blood runs, the
  hosts or shortcuts from before stay until you fix it, so a typo doesn't take one away. A misspelt name
  counts too, such as `[[shortcuts.binding]]`.
- `shortcuts.replace_defaults` is ignored while a shortcut has a mistake, so a typo can't leave you without
  keys.
- If the file isn't valid TOML, nothing in it applies. You get one message with its place, and everything
  stays as it was.

`rex-blood check-config` lists the mistakes in the file and in your themes and does nothing else.

## state.toml

You don't need to touch this file, and rex-blood keeps it safe:

- Several windows can use it at once. Each one puts in only what you changed there, so none takes back what
  you did in another. When you change the same setting in two windows, the later change is kept. A window that
  is open already doesn't take over changes from another one.
- `state.toml.lock` beside it is how the windows take turns. It is always empty and does no harm.
- If the file is damaged, rex-blood uses what it can still read, says so, and copies the file as it was to
  `state.toml.broken`. Only the newest damaged file is kept.
- `version` says which rex-blood can write the file. One from a later rex-blood is read as far as this one
  understands it and never written, so what you change in the app is then lost when the window closes.

## Settings

The field above the pages of the Settings finds a setting by its title, its description or its name in this file.

Font sizes are in points, which are 1/72 inch. There are 96 pixels to the inch, so 14.5 points are about 19.3
pixels. The sizes of the window's own parts are in pixels. Both grow with the scale of your display.

Every setting can be written under its table or in one line: `[font]` and then `size = 13` is the same as
`font.size = 13`. In a setting that takes one of a few words, `-` and `_` are the same.

### Font

| Setting | Default | Use | What it does |
|---|---|---|---|
| `font.family` | `"Maple Mono NF"` | text in quotes that isn't empty | The terminal font. The settings page lists the installed ones. |
| `font.size` | `14.5` | a number from 8 to 48 | In points, which are 1/72 inch. |
| `font.weight` | `500` | a whole number from 1 to 1000 | 400 is regular, 500 medium, 700 bold. |
| `font.bold_weight` | none | a whole number from 1 to 1000 | The weight of bold text. Left out, it is 300 more than `font.weight`, up to 900. |
| `font.fallbacks` | `[]` | a list of text, such as ["one", "two"] | Fonts to try, in order, for characters the font lacks. Emoji come from a colour font first. |
| `font.line_height` | `1.0` | a number from 0.8 to 2 | A multiple of the font's own row height. |
| `font.ligatures` | `true` | true or false | Draws characters such as -> and != as one symbol, where the font has it. |

### Appearance

| Setting | Default | Use | What it does |
|---|---|---|---|
| `appearance.mode` | `"system"` | "system", "light" or "dark" | `system` follows the desktop's light or dark setting. |
| `appearance.dark_theme` | `"catppuccin-mocha"` | text in quotes that isn't empty | The theme in dark mode. |
| `appearance.light_theme` | `"merino-light"` | text in quotes that isn't empty | The theme in light mode. |
| `appearance.terminal_theme` | `"follow_window"` | "follow_window", "follow_server" or a theme's name | Terminals look like the window, keep the server's colours, or have a theme of their own. |
| `appearance.background_opacity` | `1.0` | a number from 0 to 1 | 1 is opaque. |
| `appearance.improve_contrast` | `true` | true or false | Moves text that can hardly be read away from its background. |

### Sidebar

| Setting | Default | Use | What it does |
|---|---|---|---|
| `sidebar.open` | `true` | true or false | Whether the sidebar is open. |
| `sidebar.width` | `236` | a whole number from 200 to 360 | In pixels. |
| `sidebar.idle_in_activity` | `true` | true or false | Also lists programs that say they are idle in the activity view. |

### Tabs

| Setting | Default | Use | What it does |
|---|---|---|---|
| `tabs.position` | `"sidebar"` | "sidebar" or "top" | Tabs in the sidebar or along the top. |
| `tabs.icon_count` | `1` | a whole number from 0 to 5 | How many program icons a tab shows. |
| `tabs.icon_color` | `"never"` | "never", "active_panes", "active_tabs" or "always" | Which program icons have colours: none, that of the focused pane, those of the tab on show, or all. |
| `tabs.new_tab_directory` | `"inherit"` | "inherit", "home" or a folder's whole path, such as "~/src" | A new tab or pane starts in the focused pane's directory, in your home directory or in this folder. `~` is your home on the host. Where the folder doesn't exist, it starts at home. |
| `tabs.prefer_generated_titles` | `true` | true or false | Names a tab after its program and folder instead of the title that the shell set. |
| `tabs.closing_last` | `"keep_session"` | "keep_session" or "close_session" | What happens to a session when its last tab closes or the last program in it ends. |
| `tabs.fill_width` | `false` | true or false | Tabs along the top share the whole width. |

### Panes

| Setting | Default | Use | What it does |
|---|---|---|---|
| `panes.density` | `"compact"` | "compact" or "comfortable" | Panes edge to edge, or with space around them. |
| `panes.headers` | `"auto"` | "auto", "always", "hidden" or "hover" | `auto` shows a header on every pane of a split and on floating ones, and none on a pane alone. `hover` shows one over the top of a pane while the pointer rests there. |
| `panes.padding` | `8.0` | a number from 0 to 32 | Space around the terminal, in pixels. |
| `panes.padding_vertical` | none | a number from 0 to 32 | Space above and below, when it differs from `panes.padding`. |
| `panes.fill_padding` | `true` | true or false | Gives the padding the background that a program gave the cells next to it. |
| `panes.fade_inactive` | `true` | true or false | Dims the terminals that don't have the keyboard. |
| `panes.inactive_opacity` | none | a number from 0.2 to 1 | How much of those terminals stays. Left out, it is 0.6 on a dark ground and 0.92 on a light one. |
| `panes.fade_inactive_headers` | `true` | true or false | Dims their headers. |
| `panes.fade_headers_in_inactive_window` | `true` | true or false | Dims every header while another window is in front. |
| `panes.highlight_active` | `false` | true or false | Outlines the pane that has the keyboard. |
| `panes.highlight_color` | `"accent"` | "accent", "red", "blue", "green", "yellow", "cyan", "magenta" or "text" | The colour of that outline: the window theme's accent, or one of the terminal theme's. |
| `panes.focus_follows_mouse` | `false` | true or false | Moving the pointer into a pane focuses it. |
| `panes.autobalance` | `true` | true or false | Evens out a tab's panes when one opens or closes. Dividers that you dragged stay. |

### Notifications

| Setting | Default | Use | What it does |
|---|---|---|---|
| `notifications.show_in_tabs` | `true` | true or false | Shows on each tab what its agents and programs are doing. |
| `notifications.show_working_in_tabs` | `false` | true or false | Also has the word “Working” beside the spinner, which turns either way. Needs `show_in_tabs`. |
| `notifications.desktop` | `true` | true or false | Desktop notifications. Off turns off all of those below. |
| `notifications.blocked` | `true` | true or false | Notifies when an agent needs you. |
| `notifications.error` | `true` | true or false | Notifies when an agent or program fails. |
| `notifications.done` | `true` | true or false | Notifies when one finishes. |
| `notifications.working` | `false` | true or false | Notifies when one starts working. |
| `notifications.program_messages` | `true` | true or false | Passes on notifications that programs send. |

### Clipboard

| Setting | Default | Use | What it does |
|---|---|---|---|
| `clipboard.copy_on_select` | `false` | true or false | Copies text as soon as you select it. |
| `clipboard.write` | `"allow"` | "allow", "ask" or "deny" | Whether programs in a terminal may replace the clipboard. |
| `clipboard.read` | `"ask"` | "ask", "allow" or "deny" | Whether programs in a terminal may read it. |

### Terminal

| Setting | Default | Use | What it does |
|---|---|---|---|
| `terminal.cursor_style` | `"block"` | "block", "bar" or "underline" | The cursor's shape, unless a program sets one. |
| `terminal.cursor_blink` | `"off"` | "off", "slow", "normal" or "fast" | How fast the cursor blinks. |
| `terminal.cursor_force` | `false` | true or false | Keeps the shape of `terminal.cursor_style`, whatever a program asks for. |
| `terminal.cursor_thickness` | none | a number from 0.5 to 3 | In pixels, for a bar, an underline and the outline of a block that doesn't have the keyboard. Left out, it is 2, and 1.5 for the outline. |
| `terminal.scroll_multiplier` | `1.0` | a number from 0.25 to 5 | 2 scrolls twice as far. |
| `terminal.links_open_apps` | `"ask_first"` | "ask_first", "always_open" or "never_open" | What a link that opens another app does. Web and mail links always open. |
| `terminal.images` | `true` | true or false | Shows images that programs draw. Without it their room stays empty. |
| `terminal.bold_is_bright` | `false` | true or false | Draws bold text in the bright one of its colour. |
| `terminal.links_open_files` | `"ask_first"` | "ask_first", "always_open" or "never_open" | What a link to a file does. |
| `terminal.recent_paths` | `true` | true or false | Lists the paths you inserted last first in Insert Path. It keeps up to 20 for each host in `state.toml`, and none when this is off. |

| `terminal.startup_command` | none | a program and its arguments, such as "fish --private" | What new tabs, panes and sessions on this computer run instead of your shell. Your login shell starts it, so it is found on your `PATH`. |

### Closing

| Setting | Default | Use | What it does |
|---|---|---|---|
| `closing.confirm` | `"always"` | "always", "never" or "if_program" | Asks before closing. `if_program` asks only while a program runs that doesn't say it is idle. |
| `closing.undo` | `"1m"` | "off", or a time in seconds or minutes from "1s" to "10m" | How long something closed can be brought back. Rex servers older than 1.0.2 always keep it for about a minute. |

### This client

| Setting | Default | Use | What it does |
|---|---|---|---|
| `client.label` | none | text in quotes that isn't empty | What servers call this client. Left out, it is the computer's name. |
| `client.remote_control` | `true` | true or false | Lets `rex do` and other clients of this computer's own server run actions in this one. |
| `client.local_rex_config` | `true` | true or false | Uses this computer's Rex config in sessions on other hosts too. |

### Hosts

| Setting | Default | Use | What it does |
|---|---|---|---|
| `hosts` | none | a list of tables, each under [[hosts]] | Rex servers on other computers. Each has a `name` and an `address`, and may have `remote_control`. |

### Shortcuts

| Setting | Default | Use | What it does |
|---|---|---|---|
| `shortcuts.replace_defaults` | `false` | true or false | Starts without rex-blood's own shortcuts. |
| `shortcuts.show_hints` | `true` | true or false | Shows what can follow after the first key of a sequence. |
| `shortcuts.bindings` | none | a list of tables, each under [[shortcuts.bindings]] | Shortcuts to add. Each has `keys` and an `action`, and may have `args`, `when` and `mode`. |
| `shortcuts.removals` | none | a list of tables, each under [[shortcuts.removals]] | Keys to free. Each has `keys`, and may have an `action` and a `mode`. |

## Hosts in detail

```toml
[[hosts]]
name = "Build machine"
address = "http://build.example:7297"
remote_control = true
```

- `address` is `http://` with a name or an IP address and a port, or the path of a Unix socket, such as
  `unix:///run/build/rex.sock`. You can leave out `http://` and `unix://`. A name or an IPv4 address with
  nothing around it means port 7297. An IPv6 address goes in brackets: `http://[2001:db8::7]:7297`.
- rex-blood can't connect over HTTPS or SSH itself. You can forward the server's socket or port with `ssh -L`
  and use the forwarded one.
- To reach a port of a host from this computer, run Forward Port… while one of its terminals has the focus, or
  Ctrl+click a link to `localhost` in it. Nothing needs to be set up for that.
- Two hosts can't have the same address.
- `remote_control = true` lets that server and its other clients run actions in this one, such as closing a
  tab. It is off unless you turn it on, because it trusts everyone who can use that server. While it is off
  and a program there tries, a message in the window says so. That server's own `init.lua` can then do less here
  too: see [What another host's config can't do](#what-another-hosts-config-cant-do).
- This computer's own server is always there. You don't list it, and `client.remote_control` is the setting
  for it. It is on, because whoever can use that server's socket can already run programs as you. A server
  given with `--server` or `REX_SERVER` that isn't a socket file counts as another host: to let its programs
  in, list its address here with `remote_control = true`.
- A host that you added in the app isn't in this file. You can give it another name or address and move it up
  and down on the Hosts page of the settings and in the host's own menu. With another address it keeps its name,
  its place, its recent sessions and its paths. rex-blood keeps all of that in `state.toml`. For a host that is listed here,
  both places say that it is set in `config.toml`.

## Themes of your own

A file in `themes/` beside `config.toml` is a theme, and its name is the one for `appearance.dark_theme`,
`light_theme` and `terminal_theme`. The file can be a link. It is a theme for Ghostty, or one of iTerm2's
`.itermcolors` files, whose name counts without that ending:

```
# ~/.config/rex-blood/themes/garden
background = #101418
foreground = #d0d8e0
cursor-color = #e0b070
selection-background = #304050
palette = 0=#1b2128
palette = 1=#d06070
```

- A theme needs a background and a foreground. What it leaves out is as in Ghostty: its own 16 colours, a
  cursor with the colour of the text, and a selection that swaps the two.
- The window's own parts get colours made from the terminal's.
- **Import Theme File…** in the command palette and in the list of themes reads a Ghostty or iTerm2 file, writes
  its colours as a Ghostty theme to `$XDG_DATA_HOME/rex-blood/themes/` and uses that. A theme in `themes/`
  beside `config.toml` counts instead of an imported one with its name, and both count instead of one that comes
  with rex-blood.
- rex-blood reads a file again when it changes. It reads at most 200 of them, each up to 64 KiB.
- A line that can't be used is left out, and Diagnostics names it. Settings that aren't about colours are
  ignored, so a whole Ghostty config works, too. So are colours 16 to 255 of its palette.

To take back an imported theme, delete its file.

## Shortcuts in detail

```toml
[[shortcuts.bindings]]
keys = "ctrl+b > d"
action = "pane.split"
args = { direction = "down" }

[[shortcuts.bindings]]
keys = "alt+g"
action = "client.find.next"
when = "searching"

[[shortcuts.removals]]
keys = "ctrl+k"
action = "session.switch"
```

- `keys` is one shortcut, or several with `>` between them to press one after the other. It can also be a
  list, `["ctrl+b", "d"]`, which you need when one of the keys is `>` itself.
- A key is named by the character it types on your keyboard. `ctrl+[KeyT]` is the key where a US keyboard has T
  instead, whatever yours types there. The names are the
  [W3C codes](https://www.w3.org/TR/uievents-code/#code-value-tables), such as `[Digit1]` and `[Slash]`. Once you have
  pressed the key, rex-blood shows such a shortcut with the character that is on it.
- `action` is the name of an action of rex-blood, of Rex or of your own Rex config.
- `args` is a table of the action's arguments. Those of rex-blood's own actions are checked with the rest of
  the file. Only the server knows the others, and it says so when they don't fit.
- `when = "searching"` makes a shortcut work only while Find is open, whatever its action is. The same keys
  can do something else the rest of the time. `when = "always"` is the same as leaving it out.
- `mode` puts a shortcut in one of Rex's key modes, such as `resize`.
- A removal frees the keys from rex-blood's own shortcuts and from those of the Rex config. With an
  `action` it frees them from that action only. It never touches your own `bindings`, so to replace a
  shortcut, remove the keys and bind them again.
- `replace_defaults = true` starts without any of rex-blood's own shortcuts.

### Changing a shortcut in the app

**Change Shortcut…** in the command palette opens the list of all shortcuts in Settings. Click one, or select it
with the arrow keys and press Enter, and press the new keys. rex-blood says at once which shortcut has them now.
Enter saves them and Escape leaves everything as it was. To give a shortcut to an action that has none, type its
name in the list.

- The first key needs Ctrl or Alt, or it is a function key, or it is held with Shift and types no text. In one of
  Rex's key modes any key will do. Escape, Enter, Backspace and Delete on their own steer the recording, and the
  desktop keeps the Super key, so bind those in `config.toml`.
- With no new key pressed yet, Backspace takes the shortcut away, and Delete takes back what you changed.
  **Take Back All…** in the list does so for all of them.
- rex-blood keeps the changes in `state.toml` and never writes `config.toml`. A shortcut from `config.toml` is
  marked Managed. You can't change it in the app, and its keys can't be given to anything else.

### Which shortcut wins

When keys are bound in several places, the first of these wins:

| Order | Bound in | For example |
|---|---|---|
| 1 | `config.toml` | It binds `alt+t` to `pane.zoom`. `Alt+T` zooms the pane everywhere, whatever the others say. |
| 2 | The app | In Settings you gave `Alt+Y` to New Tab. It opens a tab, although `init.lua` binds it to `pane.zoom`. |
| 3 | `init.lua` on this computer | It binds `alt+u` to `client.tab.new`, and the host's `init.lua` to `pane.zoom`. `Alt+U` opens a tab. |
| 4 | `init.lua` on the host that has the session | It binds `alt+d` to `pane.split.down`. In that host's sessions `Alt+D` splits downwards, not to the right as rex-blood has it. |
| 5 | rex-blood's own shortcuts | Nobody else binds `alt+n`. `Alt+N` makes a session. |

- For a session on this computer, 3 and 4 are the same file. `client.local_rex_config = false` leaves out 3 for
  sessions on other hosts, and so does having no Rex server on this computer.
- Until a server has answered, only 1, 2 and 5 count.
- Within `config.toml` the later of two bindings with the same keys wins. While Find is open, those with
  `when = "searching"` come before all others.
- A removal in `config.toml` takes the keys from all the others.

### What another host's config can't do

Whoever runs a server elsewhere writes its `init.lua`. Unless the host is listed with `remote_control = true`, that
file reaches the sessions of its own host and not much more:

| What it wants | From a shortcut | After an action of its own |
|---|---|---|
| Something with its own sessions, tabs and panes | yes | yes, while one of its sessions is on show |
| Paste, open an address, change a setting, import a theme from a file | no | no |
| Anything else in the window, such as going to another host's session, opening a window, choosing a theme or closing one | only with Ctrl, Alt or Super, a function key, or in a key mode | no |

- A key that you write with or that moves the cursor therefore never does something outside that host's sessions.
- Diagnostics names each shortcut that was left out. A message says what was left out of an action.
  One answer can have at most 32 things done.
- To have such a shortcut all the same, bind it in this computer's `config.toml` or `init.lua`, which may do anything.
- A shortcut there that names an action of this computer's `init.lua` runs the host's own action of that name. Only
  one that you have too, on the same keys, runs this computer's.
- Of one server, 500 shortcuts count, with at most 5 keys each. Its actions can have 16 questions open at once.

A link that a program says you clicked opens at once only within 2 seconds after you pressed a key or a button in its
pane. Otherwise you see the whole address and decide. A file that you open from another computer is saved under the name
you agreed to. If opening it could start a program, as with `.desktop`, `.AppImage`, `.sh` or `.jar`, rex-blood says where
it lies and leaves the rest to you.

### Changing a setting with a shortcut

The official actions called `client.setting` change a setting from a shortcut, `rex do` or Lua, for nearly every
setting that has a counterpart here. The command palette has those that need no number or text. They change it for
good, as Settings does. One that `config.toml` sets stays as it is, and rex-blood says so.

```toml
[[shortcuts.bindings]]
keys = "ctrl+alt+l"
action = "client.setting.interface.toolbar.layout"

[[shortcuts.bindings]]
keys = "ctrl+alt+]"
action = "client.setting.interface.pane_padding.horizontal"
args = { increase = 2 }
```

- `value` is the new value. Without it a switch turns and a choice goes on to the next one.
- A number takes `value`, `increase`, `decrease` or `reset = true`, and stays in its range.
- A status takes `notifications` for its desktop notification, `value` for all it has, and `working` also `tabs`.

| Action, after `client.setting.` | Setting | Values |
|---|---|---|
| `notifications.activity.tab_activity` | `notifications.show_in_tabs` | true or false |
| `notifications.activity.idle_in_activity` | `sidebar.idle_in_activity` | true or false |
| `notifications.activity.system_notifications` | `notifications.desktop` | true or false |
| `notifications.activity.status_working` | `notifications.working`, `notifications.show_working_in_tabs` | `value`, `notifications` or `tabs` |
| `notifications.activity.status_blocked` | `notifications.blocked` | `value`, `notifications` |
| `notifications.activity.status_error` | `notifications.error` | `value`, `notifications` |
| `notifications.activity.status_done` | `notifications.done` | `value`, `notifications` |
| `notifications.macos.terminal_notifications` | `notifications.program_messages` | true or false |
| `interface.appearance.scheme` | `appearance.mode` | `auto`, `light`, `dark` |
| `interface.toolbar.layout` | `tabs.position` | `above`, `left` |
| `interface.tab_behavior.fill` | `tabs.fill_width` | true or false |
| `interface.tab_closing.last_tab` | `tabs.closing_last` | `close_session`, `keep_session` |
| `interface.undo_close.confirm` | `closing.confirm` | `never`, `automatic`, `always` |
| `interface.tabs.color` | `tabs.icon_color` | `always`, `active_panes`, `active_tabs`, `never` |
| `interface.tabs.count` | `tabs.icon_count` | 0 to 5, in steps of 1 |
| `interface.panes.density` | `panes.density` | `comfortable`, `compact` |
| `interface.panes.headers` | `panes.headers` | `always_show`, `on_hover`, `hidden` |
| `interface.pane_padding.horizontal` | `panes.padding` | 0 to 32, in steps of 1 |
| `interface.pane_padding.vertical` | `panes.padding_vertical` | 0 to 32, in steps of 1 |
| `interface.pane_padding.color` | `panes.fill_padding` | `off`, `automatic` |
| `interface.active_panes.active_border` | `panes.highlight_active` | true or false |
| `interface.active_panes.active_border_color` | `panes.highlight_color` | `accent`, `red`, `blue`, `green`, `yellow`, `cyan`, `magenta`, `text` |
| `interface.inactive_panes.content_opacity` | `panes.inactive_opacity` | 0.2 to 1, in steps of 0.05 |
| `interface.splits_focus.autobalance` | `panes.autobalance` | true or false |
| `interface.splits_focus.focus_follows_mouse` | `panes.focus_follows_mouse` | true or false |
| `themes.light.palette` | `appearance.light_theme` | text |
| `themes.dark.palette` | `appearance.dark_theme` | text |
| `terminal.typography.font` | `font.family` | text |
| `terminal.typography.size` | `font.size` | 8 to 48, in steps of 0.5 |
| `terminal.typography.line_height` | `font.line_height` | 0.8 to 2, in steps of 0.05 |
| `terminal.advanced_fonts.ligatures` | `font.ligatures` | true or false |
| `terminal.advanced_fonts.fallback_fonts` | `font.fallbacks` | text, with commas between the fonts |
| `terminal.colors.contrast` | `appearance.improve_contrast` | true or false |
| `terminal.colors.bold_bright` | `terminal.bold_is_bright` | `off`, `always` |
| `terminal.cursor.blink` | `terminal.cursor_blink` | `off`, `slow`, `normal`, `fast` |
| `terminal.cursor.style` | `terminal.cursor_style` | `block`, `bar`, `underline` |
| `terminal.cursor.force` | `terminal.cursor_force` | true or false |
| `terminal.keyboard.sequence_hints` | `shortcuts.show_hints` | true or false |
| `terminal.selection.copy_on_select` | `clipboard.copy_on_select` | true or false |
| `terminal.links.custom_schemes` | `terminal.links_open_apps` | `ask`, `always`, `never` |
| `terminal.titles.prefer_generated` | `tabs.prefer_generated_titles` | true or false |
| `terminal.path_browser.recent_paths` | `terminal.recent_paths` | true or false |

| `terminal.shell.command` | `terminal.startup_command` | text |

### rex-blood's own shortcuts

You can write the keys in `config.toml` as they are here, or in lower case, with two exceptions. `Alt+Plus` is
`alt++`. `Alt+0` to `Alt+9` are bound by their place on the keyboard, so that they work on every layout: to
remove `Alt+1`, write `alt+[Digit1]`.

| Keys | What it does | Action |
|---|---|---|
| `Ctrl+Shift+P`, `Alt+Shift+P` | Command Palette… | `client.palette.toggle` |
| `Alt+P` | Go to Anything… | `pane.go_to` |
| `Ctrl+,`, `Alt+,` | Settings… | `client.settings` |
| `Alt+Shift+,` | Diagnostics | `client.diagnostics` |
| `Ctrl+Alt+F` | Toggle Full Screen | `client.window.fullscreen.toggle` |
| `Alt+Shift+N` | New Window | `client.window.new` |
| `Alt+Shift+W` | Close Window | `client.window.close` |
| `Alt+Shift+.` | Dismiss Notice | `client.notice.dismiss` |
| `Ctrl+Shift+W`, `Alt+W` | Close | `client.close` |
| `Ctrl+Shift+B`, `Alt+/` | Toggle Sidebar | `client.sidebar.toggle` |
| `Alt+.` | Toggle Activity | `client.sidebar.activity.toggle` |
| `Alt+Shift+F` | Filter Tabs… | `client.sidebar.filter.focus` |
| `Alt+Shift+S` | Toggle Tab Placement | `client.tab_style.toggle` |
| `Ctrl+Alt+T` | Toggle Toolbar | `client.toolbar.toggle` |
| `Ctrl+Alt+Shift+T` | Toggle Pane Headers | `client.pane_headers.toggle` |
| `Ctrl+Shift+N`, `Alt+N` | New Session | `session.new` |
| `Ctrl+Alt+N` | New Session on Host… | `session.new.on_host` |
| `Ctrl+Shift+K`, `Alt+K` | Change Session… | `session.switch` |
| `Alt+R` | Refresh Sessions | `session.refresh` |
| `Alt+Shift+T` | Undo Close | `session.undo_close` |
| `Ctrl+Shift+T`, `Alt+T` | New Tab | `client.tab.new` |
| `Ctrl+Alt+W` | Close Tab | `client.tab.close` |
| `Ctrl+PageDown`, `Alt+Shift+]`, `Ctrl+Tab` | Next Tab | `client.tab.next` |
| `Ctrl+PageUp`, `Alt+Shift+[`, `Ctrl+Shift+Tab` | Previous Tab | `client.tab.previous` |
| `Ctrl+Shift+Up` | Move Tab Backward | `client.tab.move.backward` |
| `Ctrl+Shift+Down` | Move Tab Forward | `client.tab.move.forward` |
| `Ctrl+Alt+U` | Mark Tab as Unread | `client.tab.unread` |
| `Ctrl+Alt+[` | Go Back | `client.navigate.back` |
| `Ctrl+Alt+]` | Go Forward | `client.navigate.forward` |
| `Alt+Shift+Left` | Split Pane Left | `pane.split.left` |
| `Alt+Shift+Right`, `Alt+D` | Split Pane Right | `pane.split.right` |
| `Alt+Shift+Up` | Split Pane Up | `pane.split.up` |
| `Alt+Shift+Down`, `Alt+Shift+D` | Split Pane Down | `pane.split.down` |
| `Alt+Enter` | Split Pane Best Fit | `pane.split.auto` |
| `Ctrl+Alt+Left` | Focus Pane Left | `pane.focus.left` |
| `Ctrl+Alt+Right` | Focus Pane Right | `pane.focus.right` |
| `Ctrl+Alt+Up` | Focus Pane Up | `pane.focus.up` |
| `Ctrl+Alt+Down` | Focus Pane Down | `pane.focus.down` |
| `Alt+]` | Focus Next Pane | `pane.focus_next` |
| `Alt+[` | Focus Previous Pane | `pane.focus_previous` |
| `Ctrl+Alt+Shift+Left` | Move Pane Left | `pane.move.left` |
| `Ctrl+Alt+Shift+Right` | Move Pane Right | `pane.move.right` |
| `Ctrl+Alt+Shift+Up` | Move Pane Up | `pane.move.up` |
| `Ctrl+Alt+Shift+Down` | Move Pane Down | `pane.move.down` |
| `Ctrl+Alt+Enter` | Float Pane | `pane.float` |
| `Ctrl+Alt+M` | Minimise Floating Pane | `pane.minimize_floating` |
| `Ctrl+Alt+Shift+Enter` | Minimise All Floating Panes | `pane.minimize_all_floating` |
| `Alt+Shift+Enter` | Zoom Pane | `pane.zoom` |
| `Alt+Shift+G` | Go to Directory… | `pane.go_to_directory` |
| `Ctrl+Alt+I` | Insert Path… | `pane.insert_path` |
| `Alt+A` | Select All | `pane.select_all` |
| `Alt+C`, `Ctrl+Shift+C` | Copy | `pane.copy` |
| `Alt+V`, `Ctrl+Shift+V` | Paste | `pane.paste` |
| `Alt+Shift+C` | Enter Copy Mode | `pane.copy_mode.enter` |
| `Ctrl+Shift+F`, `Alt+F` | Find… | `client.find.open` |
| `Alt+Up` | Jump to Previous Prompt | `client.prompt.previous` |
| `Alt+Down` | Jump to Next Prompt | `client.prompt.next` |
| `Shift+PageUp`, `Alt+PageUp` | Scroll Page Up | `client.scroll.page_up` |
| `Shift+PageDown`, `Alt+PageDown` | Scroll Page Down | `client.scroll.page_down` |
| `Alt+Home` | Scroll to Top | `client.scroll.top` |
| `Alt+End` | Scroll to Bottom | `client.scroll.bottom` |
| `Alt+Plus`, `Alt+Shift+=`, `Alt+=` | Increase Font Size | `client.font.increase` |
| `Alt+-` | Decrease Font Size | `client.font.decrease` |
| `Ctrl+0`, `Alt+0` | Reset Font Size | `client.font.reset` |
| `Alt+1` | Go to Tab 1 | `client.tab.goto` with `args = { index = 1 }` |
| `Alt+2` | Go to Tab 2 | `client.tab.goto` with `args = { index = 2 }` |
| `Alt+3` | Go to Tab 3 | `client.tab.goto` with `args = { index = 3 }` |
| `Alt+4` | Go to Tab 4 | `client.tab.goto` with `args = { index = 4 }` |
| `Alt+5` | Go to Tab 5 | `client.tab.goto` with `args = { index = 5 }` |
| `Alt+6` | Go to Tab 6 | `client.tab.goto` with `args = { index = 6 }` |
| `Alt+7` | Go to Tab 7 | `client.tab.goto` with `args = { index = 7 }` |
| `Alt+8` | Go to Tab 8 | `client.tab.goto` with `args = { index = 8 }` |
| `Alt+9` | Go to Last Tab | `client.tab.goto` with `args = { index = -1 }` |
| `Alt+Backspace` | Send Ctrl+U | `pane.send_key` with `args = { key = "ctrl+u" }` |
| `Alt+Left` | Send Ctrl+A | `pane.send_key` with `args = { key = "ctrl+a" }` |
| `Alt+Right` | Send Ctrl+E | `pane.send_key` with `args = { key = "ctrl+e" }` |
| `Alt+G` | Find Next, while Find is open | `client.find.next` |
| `Alt+Shift+G` | Find Previous, while Find is open | `client.find.previous` |

Two of the official actions have no shortcut of their own here. `client.toolbar.reveal` hides the toolbar, and
`client.pane_header.reveal` the headers of the panes. While those are hidden, they show the toolbar, or the header of
the focused pane, over the panes for three seconds, and longer while the pointer is on it.

## With Home Manager

The flake's Home Manager module, `homeModules.default`, adds `programs.rex-blood`. `settings` becomes
`config.toml` as it is, so its names are the ones above. TOML has no `null`, so leave a setting out instead of
setting it to `null`, and write a shortcut without an action as a removal.

`themes` is a set of [themes of your own](#themes-of-your-own). Each is a file, such as
`themes.garden = ./garden.itermcolors`, or the text of one, and its name is the one that `settings` uses.

Building your configuration runs `rex-blood check-config` on the files, so a mistake stops
`home-manager switch`:

```
rex-blood can't use all of programs.rex-blood's settings and themes. Lines and columns are those of the files made from them:
/nix/store/...-rex-blood-config/config.toml:2:1: font.siz: There is no such setting. Did you mean font.size?
```

Write every path in `settings` as a string, in double quotes. Nix copies a path of its own kind, such as `./notes`, into its
store, and rex-blood would then use the copy. The module refuses one and says which setting it is.

The module installs the flake's own package. Set `package` to use another one. With `package = null` it
installs nothing and doesn't check the files.

```nix
let
  bind = keys: action: {inherit keys action;};
  free = keys: {inherit keys;};
in {
  programs.rex-blood = {
    enable = true;

    settings = {
      font = {
        family = "Invented Mono";
        size = 13;
        weight = 450;
      };
      appearance = {
        mode = "system";
        light_theme = "alpine-milk";
        dark_theme = "midnight";
        terminal_theme = "follow_window";
        background_opacity = 0.95;
      };
      tabs = {
        position = "sidebar";
        icon_color = "never";
      };
      panes = {
        density = "compact";
        fade_inactive = true;
      };
      notifications.show_in_tabs = true;

      hosts = [
        {
          name = "Build machine";
          address = "http://build.example:7297";
        }
      ];

      shortcuts = {
        bindings =
          [
            (bind "alt+n" "session.new")
            (bind "alt+backspace" "pane.send_key" // {args.key = "ctrl+u";})
            (bind "alt+g" "client.find.next" // {when = "searching";})
            (bind "ctrl+b > d" "pane.split" // {args.direction = "down";})
          ]
          ++ builtins.genList (n:
            bind "alt+[Digit${toString (n + 1)}]" "client.tab.goto" // {args.index = n + 1;})
          3;
        removals = [
          (free "ctrl+shift+n")
          (free "ctrl+k" // {action = "session.switch";})
        ];
      };
    };
  };
}
```

When several modules set `bindings`, Nix joins their lists, and `removals` don't take anything out of them. To
change a shortcut from a shared module, bind its keys again with `lib.mkAfter`, because the later one is tried
first. Bind them to `client.key.forward` to give them to the program in the pane:

```nix
programs.rex-blood.settings.shortcuts.bindings = lib.mkAfter [
  (bind "alt+n" "client.key.forward")
];
```

### Coming from a Nix module for Rex Rune

| Rex Rune | rex-blood |
|---|---|
| `font_family`, `font_size`, `font_fallbacks` | `font.family`, `font.size`, `font.fallbacks` |
| `font_size_unit = "pt"` | Always points |
| `terminal.font.weight`, `terminal.font.bold_weight` | `font.weight`, `font.bold_weight` |
| `terminal.font.line_height = 10` (per cent added) | `font.line_height = 1.1` |
| `match_system_appearance = true` | `appearance.mode = "system"` |
| `dark_chrome_theme`, `light_chrome_theme` | `appearance.dark_theme`, `appearance.light_theme`, with `-` for `_` |
| `terminal_theme = "follow_chrome"` | `appearance.terminal_theme = "follow_window"` |
| `terminal_theme = "named:x"` | `appearance.terminal_theme = "x"` |
| `interface.background_opacity` | `appearance.background_opacity` |
| `sidebar_open`, `sidebar_width` | `sidebar.open`, `sidebar.width` |
| `vertical_tabs = true` | `tabs.position = "sidebar"` |
| `interface.tab_icon_count`, `interface.tab_icon_color` | `tabs.icon_count`, `tabs.icon_color` |
| `terminal.new_tab_cwd`, or `terminal.new_tab_cwd_path` if that is `"custom"` | `tabs.new_tab_directory` |
| `generated_titles` | `tabs.prefer_generated_titles` |
| `pane_density`, `pane_header`, `pane_padding` | `panes.density`, `panes.headers`, `panes.padding` |
| `interface.pane_padding_vertical` | `panes.padding_vertical` |
| `interface.fade_inactive_panes` | `panes.fade_inactive` |
| `interface.fade_inactive_pane_headers` | `panes.fade_inactive_headers` |
| `interface.fade_pane_headers_in_inactive_window` | `panes.fade_headers_in_inactive_window` |
| `interface.highlight_active_pane` | `panes.highlight_active` |
| `interface.focus_follows_mouse` | `panes.focus_follows_mouse` |
| `notifications.system_notifications` | `notifications.desktop` |
| The rest of `notifications.*` | The same names |
| `terminal.copy_on_selection` | `clipboard.copy_on_select` |
| `terminal.cursor_style`, `terminal.cursor_blink`, `terminal.scroll_multiplier`, `terminal.links_open_apps` | The same names |
| `interface.close_confirm`, `interface.undo_close` | `closing.confirm`, `closing.undo` |
| `client_label`, `local_rex_config` | `client.label`, `client.local_rex_config` |
| `hosts = [ { label; endpoint; } ]` | `hosts = [ { name; address; } ]`, with `http://` for `ws://`. Leave out this computer's own server. |
| `hosts[].remote_control` | `hosts[].remote_control`, or `client.remote_control` for this computer's own server |
| `shortcuts = [ { keys; action; args; } ]` | `shortcuts.bindings`, the same entries |
| `args.when = "searching"` | `when = "searching"`. The old form works too, for `client.find.next` and `client.find.previous` only. |
| `{ keys; action = null; }` | `{ keys; }` in `shortcuts.removals` |
| `recorded_shortcuts = [ { keys; action; remove = true; } ]` | `{ keys; action; }` in `shortcuts.removals` |

`rex-blood import-rune` reads Rex Rune's own `workspace.json` and `shortcuts.json` from `~/.config/rex-rune`, or
from the directory you name. Settings and shortcuts become a `config.toml`, hosts and recent sessions become a
`state.toml`, and whatever has no counterpart is listed by name. It never replaces a file. With `--to DIRECTORY`
it writes both files there, so that you can look at them first or copy from them.
