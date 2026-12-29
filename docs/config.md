# Configuration

rex-blood reads settings, hosts and shortcuts from one file and remembers what you change in the app in another. This
page describes both files, every setting, the hosts and themes of your own.

- [The files](#the-files)
- [When something is wrong](#when-something-is-wrong)
- [state.toml](#statetoml)
- [Settings](#settings): [Font](#font), [Appearance](#appearance), [Sidebar](#sidebar), [Tabs](#tabs), [Panes](#panes),
  [Notifications](#notifications), [Clipboard](#clipboard), [Terminal](#terminal), [Closing](#closing),
  [This client](#this-client), [Hosts](#hosts), [Shortcuts](#shortcuts)
- [Hosts in detail](#hosts-in-detail)
- [Themes of your own](#themes-of-your-own)

Three other pages go on from here: [shortcuts.md](shortcuts.md), [config-lua.md](config-lua.md) for a config in Lua, and
[nix.md](nix.md) for Home Manager.

## The files

| File | Who writes it | What is in it |
|---|---|---|
| `$XDG_CONFIG_HOME/rex-blood/config.toml` (usually `~/.config/rex-blood/config.toml`), or [`init.lua`](config-lua.md) in its place | You, or Nix | Your settings, hosts and shortcuts. rex-blood only reads it, so it can be read-only. |
| `$XDG_STATE_HOME/rex-blood/state.toml` (usually `~/.local/state/rex-blood/state.toml`) | rex-blood | What you changed in the app, and [what it remembers](#statetoml). |
| `$XDG_CONFIG_HOME/rex-blood/themes/` | You, or Nix | [Themes of your own](#themes-of-your-own), one in each file. |
| `$XDG_DATA_HOME/rex-blood/themes/` (usually `~/.local/share/rex-blood/themes/`) | rex-blood | Themes that you imported in the app. |

All of them are optional. [`examples/config.toml`](examples/config.toml) has every setting in it, and so has
[`examples/init.lua`](examples/init.lua). What this page says about `config.toml` holds for `init.lua` in its place too.

With `--config FILE` rex-blood reads that file instead. The option also goes with `attach` and `check-config`, before
the command or after it.

A setting in `config.toml` always wins, and the app can't change it. So leave out what you want to change in the app and
have remembered, such as `sidebar.open`. Hosts and shortcuts from `state.toml` count beside yours.

## When something is wrong

A setting with a mistake keeps the value it had before, and everything else in the file applies. When you change the
file while rex-blood runs, that is the value in use, also when you chose it in the app. When rex-blood starts, it is
what you chose in the app, or else the default. Either way the setting still counts as one of the file's, so the app
doesn't change it. rex-blood says where the mistake is:

```
config.toml:2:8: font.size: Use a number from 8 to 48.
config.toml:5:1: pane_density: There is no such setting. Did you mean panes.density?
config.toml:9:24: shortcuts.bindings[0].args.index: Use a whole number from 1, or -1 for the last tab.
```

- A host or a shortcut with a mistake is left out whole. If you made the mistake while rex-blood runs, the hosts or
  shortcuts from before stay until you fix it, so a typo doesn't take one away. One that you take away in the same save
  stays until then too. A misspelt name counts as a mistake, such as `[[shortcuts.binding]]`.
- `shortcuts.replace_defaults` is ignored while a shortcut has a mistake, so a typo can't leave you without keys.
- If the file isn't valid TOML, nothing in it applies. You get one message with its place, and everything stays as it
  was.

`rex-blood check-config` lists the mistakes in the file and in your themes and does nothing else. It ends with status 1
when there is one.

## state.toml

rex-blood keeps here the settings and shortcuts that you changed in the app, the hosts you added there and their order,
the hosts you disconnected, recent sessions, the paths you inserted, folded hosts and sessions, tabs you muted, the
window size, whether the toolbar is on, whether the activity view is on and how it is sorted.

You don't need to touch this file, and rex-blood keeps it safe:

- Several windows can use it at once. Each one puts in only what you changed there, so none takes back what you did in
  another. When you change the same setting in two windows, the later change is kept. A window that is open already
  doesn't take over changes from another one.
- `state.toml.lock` beside it is how the windows take turns. It is always empty and does no harm.
- If the file is damaged, rex-blood uses what it can still read, says so, and copies the file as it was to
  `state.toml.broken`. Only the newest damaged file is kept.
- `version` says which rex-blood can write the file. One from a later rex-blood is read as far as this one understands
  it and never written, so what you change in the app is then lost when the window closes.

## Settings

Font sizes are in points, which are 1/72 inch. On Linux there are 96 pixels to the inch, so 14.5 points are about 19.3
pixels. On a Mac a point is one logical pixel, or two device pixels on a 2× display.
The sizes of the window's own parts are in pixels. Both grow with the scale of your display.

Every setting can be written under its table or in one line: `[font]` and then `size = 13` is the same as
`font.size = 13`. In Lua it is `rex.set("font.size", 13)`. In a setting that takes one of a few words, `-` and `_` are
the same.

The search field in Settings finds a setting by its title, its description or its name here.

### Font

| Setting | Default | Use | What it does |
|---|---|---|---|
| `font.family` | `"Maple Mono NF"` | text in quotes that isn't empty | The terminal font. The settings page lists the installed ones. |
| `font.size` | `14.5` | a number from 8 to 48 | In points, which are 1/72 inch. |
| `font.weight` | `500` | a whole number from 1 to 1000 | 400 is regular, 500 medium, 700 bold. |
| `font.bold_weight` | none | a whole number from 1 to 1000 | The weight of bold text. Left out, it is 300 more than `font.weight`, up to 900. |
| `font.fallbacks` | `[]` | a list of text in quotes | Fonts to try, in order, for characters the font lacks. Emoji come from a colour font first. |
| `font.line_height` | `1.0` | a number from 0.8 to 2 | A multiple of the font's own row height. |
| `font.ligatures` | `true` | true or false | Draws characters such as -> and != as one symbol, where the font has it. |

Characters that none of these fonts has, such as Chinese or emoji, come from the fonts installed on your computer.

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
| `tabs.closing_last` | `"close_session"` | "keep_session" or "close_session" | What happens to a session when its last tab closes or the last program in it ends. |
| `tabs.fill_width` | `false` | true or false | Tabs along the top share the whole width. |

### Panes

| Setting | Default | Use | What it does |
|---|---|---|---|
| `panes.density` | `"compact"` | "compact" or "comfortable" | Panes edge to edge, or with space around them. |
| `panes.headers` | `"always"` | "auto", "always", "hidden" or "hover" | `auto` shows a header on every pane of a split and on floating ones, and none on a pane alone. `hover` shows one over the top of a pane while the pointer rests there. |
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

A floating pane has a header with every value of `panes.headers`, because it is moved by it.

### Notifications

| Setting | Default | Use | What it does |
|---|---|---|---|
| `notifications.show_in_tabs` | `true` | true or false | Shows on each tab what its agents and programs are doing. |
| `notifications.show_working_in_tabs` | `false` | true or false | Also has the word “Working” beside the spinner, which turns either way. Needs `show_in_tabs`. |
| `notifications.desktop` | `true` | true or false | Shows notifications on the desktop. Without it, `sounds` still plays for those below. |
| `notifications.blocked` | `true` | true or false | Notifies when an agent needs you. |
| `notifications.error` | `true` | true or false | Notifies when an agent or program fails. |
| `notifications.done` | `true` | true or false | Notifies when one finishes. |
| `notifications.working` | `false` | true or false | Notifies when one starts working. |
| `notifications.program_messages` | `true` | true or false | Passes on notifications that programs send. These make no sound. |
| `notifications.sounds` | `true` | true or false | Plays a sound for what `blocked`, `error`, `done` and `working` choose, and for the bell. It needs `pw-play` or `paplay`, which come with PipeWire and PulseAudio. |
| `notifications.sound_volume` | `1.0` | a number from 0.05 to 1 | How loud the sounds are. 1 is as loud as the desktop's own. |
| `notifications.bell` | `true` | true or false | A program that rings the bell makes a sound. The window also asks for attention when it isn't in front. |

### Clipboard

| Setting | Default | Use | What it does |
|---|---|---|---|
| `clipboard.copy_on_select` | `false` | true or false | Copies text as soon as you select it. |
| `clipboard.trim_paste` | `true` | true or false | Takes spaces and line breaks off the end of a single pasted line, so that a shell doesn't run it at once. |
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
| `terminal.ctrl_scroll_resizes_font` | `true` | true or false | Ctrl and the wheel change the font size until the window closes. Without it programs get the wheel then, too. |
| `terminal.links_open_apps` | `"ask_first"` | "ask_first", "always_open" or "never_open" | What a link that opens another app does. Web and mail links always open. |
| `terminal.trusted_links` | `[]` | a list of text in quotes | Links that open another app without a question while `links_open_apps` asks first, by what they start with, such as `zoommtg`. “Always Open” in the question adds one. |
| `terminal.images` | `true` | true or false | Shows images that programs draw. Without it their room stays empty. |
| `terminal.bold_is_bright` | `false` | true or false | Draws bold text in the bright one of its colour. |
| `terminal.links_open_files` | `"ask_first"` | "ask_first", "always_open" or "never_open" | What a link to a file does. |
| `terminal.recent_paths` | `true` | true or false | Lists the paths you inserted last first in Insert Path. It keeps up to 20 for each host in `state.toml`, and none when this is off. |
| `terminal.startup_command` | none | a program and its arguments, such as "fish --private" | What new tabs, panes and sessions on this computer run instead of your shell. Your login shell starts it, so it is found on your `PATH`. |

### Closing

| Setting | Default | Use | What it does |
|---|---|---|---|
| `closing.confirm` | `"if_program"` | "always", "never" or "if_program" | Asks before closing. `if_program` asks only while a program runs that doesn't say it is idle. |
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

[Hosts in detail](#hosts-in-detail) says what an address looks like and what `remote_control` allows.

### Shortcuts

| Setting | Default | Use | What it does |
|---|---|---|---|
| `shortcuts.replace_defaults` | `false` | true or false | Starts without rex-blood's own shortcuts. |
| `shortcuts.show_hints` | `true` | true or false | Shows what can follow after the first key of a sequence. |
| `shortcuts.bindings` | none | a list of tables, each under [[shortcuts.bindings]] | Shortcuts to add. Each has `keys` and an `action`, and may have `args`, `when` and `mode`. |
| `shortcuts.removals` | none | a list of tables, each under [[shortcuts.removals]] | Keys to free. Each has `keys`, and may have an `action` and a `mode`. One with a `mode` alone takes away the whole mode. |
| `shortcuts.modes` | none | a list of tables, each under [[shortcuts.modes]] | Options for key modes. Each entry has a `name`, and may be `exclusive`: then keys that the mode doesn't bind do nothing while it is on. |

[shortcuts.md](shortcuts.md) says how to write these entries, and lists rex-blood's own shortcuts.

## Hosts in detail

```toml
[[hosts]]
name = "Build machine"
address = "http://build.example:7297"
remote_control = true
```

- `address` is `http://` with a name or an IP address and a port, or the path of a Unix socket, such as
  `unix:///run/build/rex.sock`. You can leave out `http://` and `unix://`. A name or an IPv4 address with nothing around
  it means port 7297. An IPv6 address goes in brackets: `http://[2001:db8::7]:7297`.
- rex-blood can't connect over HTTPS or SSH itself. You can forward the server's socket or port with `ssh -L` and use
  the forwarded one.
- To reach a port of a host from this computer, run Forward Port… while one of its terminals has the focus, or
  Ctrl+click a link to `localhost` in it. Nothing needs to be set up for that. Programs on this computer then reach the
  port at 127.0.0.1, until you stop it on the Hosts page of the settings or the window closes.
- A program on a host can open a link here too, with `rex open URL`. In a Rex terminal `$BROWSER` does that. The link
  opens at once within 2 seconds after you pressed something in that pane, and otherwise rex-blood asks. It has to be
  the pane that you work in, unless the host has `remote_control`.
- A sign-in page that comes back to a `localhost` port of the host gets that port as well, for 10 minutes. If a program
  on this computer has the same port, the page opens and the sign-in can't come back by itself.
- Two hosts can't have the same address.
- `remote_control = true` lets that server and its other clients run actions in this one, such as closing a tab. It is
  off unless you turn it on, because it trusts everyone who can use that server. While it is off and a program there
  tries, a message in the window says so. That server's own `init.lua` can then do less here too: see
  [What another host's config can't do](shortcuts.md#what-another-hosts-config-cant-do).
- This computer's own server is always there. You don't list it, and `client.remote_control` is the setting for it. It
  is on, because whoever can use that server's socket can already run programs as you. A server given with `--server` or
  `REX_SERVER` that isn't a socket file counts as another host: to let its programs in, list its address here with
  `remote_control = true`.
- A host that you added in the app isn't in this file. You can give it another name or address and move it up and down
  on the Hosts page of the settings and in the host's own menu. With another address it keeps its name, its place, its
  recent sessions and its paths. rex-blood keeps all of that in `state.toml`. For a host that is listed here, both
  places say that it is set in `config.toml`.

A link that a program says you clicked opens at once only within 2 seconds after you pressed a key or a button in its
pane. Otherwise you see the whole address and decide. A file that you open from another computer is saved under the name
you agreed to. If opening it could start a program, as with `.desktop`, `.AppImage`, `.sh` or `.jar`, rex-blood says
where it is and leaves the rest to you.

## Themes of your own

A file in `themes/` beside `config.toml` is a theme, and its name is the one for `appearance.dark_theme`, `light_theme`
and `terminal_theme`. The file can be a link. It is a theme for Ghostty, or one of iTerm2's `.itermcolors` files, whose
name counts without that ending:

```
# ~/.config/rex-blood/themes/garden
background = #101418
foreground = #d0d8e0
cursor-color = #e0b070
selection-background = #304050
palette = 0=#1b2128
palette = 1=#d06070
```

- A theme needs a background and a foreground. What it leaves out is as in Ghostty: its own 16 colours, a cursor with
  the colour of the text, and a selection that swaps the two.
- The window's own parts get colours made from the terminal's.
- **Import Theme File…** in the command palette and in the list of themes reads a Ghostty or iTerm2 file, writes its
  colours as a Ghostty theme to `$XDG_DATA_HOME/rex-blood/themes/` and uses that. A theme in `themes/` beside
  `config.toml` counts instead of an imported one with its name, and both count instead of one that comes with
  rex-blood.
- rex-blood reads a file again when it changes. It reads at most 200 of them, each up to 64 KiB.
- A line that can't be used is left out, and Diagnostics names it. Settings that aren't about colours are ignored, so a
  whole Ghostty config works, too. So are colours 16 to 255 of its palette.

To take back an imported theme, delete its file.
