# Shortcuts

This page says how to bind, change and free keys, and which shortcut wins when several places bind the same ones. The
last two sections list all shortcuts that rex-blood has by itself.

- [In the config](#in-the-config)
- [Changing a shortcut in the app](#changing-a-shortcut-in-the-app)
- [Which shortcut wins](#which-shortcut-wins)
- [What another host's config can't do](#what-another-hosts-config-cant-do)
- [Changing a setting with a shortcut](#changing-a-setting-with-a-shortcut)
- [rex-blood's own shortcuts](#rex-bloods-own-shortcuts)
- [The keys of copy mode](#the-keys-of-copy-mode)

The examples are for `config.toml`. [config-lua.md](config-lua.md#what-to-write) shows the same in Lua. "Rex config"
means Rex's own `init.lua`, which a Rex server reads.

## In the config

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

- `keys` is one shortcut, or several with `>` between them to press one after the other. It can also be a list,
  `["ctrl+b", "d"]`. A `>` where a key has to come is that key, as in `alt+>` and `ctrl+b>>`.
- A key is named by the character it types without Shift on your keyboard. On a US keyboard `>` is therefore `shift+.`,
  and `%` is `shift+5`.
- `ctrl+[KeyT]` is the key where a US keyboard has T, whatever yours types there. The names are the
  [W3C codes](https://www.w3.org/TR/uievents-code/#code-value-tables), such as `[Digit1]` and `[Slash]`. Once you have
  pressed the key, rex-blood shows such a shortcut with the character that is on it.
- `action` is the name of an action of rex-blood, of Rex or of your own Rex config.
- `args` is a table of the action's arguments. Those of rex-blood's own actions are checked with the rest of the file.
  Only the server knows the others, and it says so when they don't fit.
- `when = "searching"` makes a shortcut work only while Find is open, whatever its action is. The same keys can do
  something else the rest of the time. `when = "always"` is the same as leaving it out.
- `mode` puts a shortcut in one of Rex's key modes, such as `resize`. It works only while that mode is on. The action
  `client.mode.enter` with `args = { name = "resize" }` turns it on. An entry under `[[shortcuts.modes]]` says whether
  that mode is `exclusive`, whatever the Rex config of this computer or of the host says.
- A removal frees the keys from rex-blood's own shortcuts and from those of the Rex config. With an `action` it frees
  them from that action only. It never touches your own `bindings`, so to replace a shortcut, remove the keys and bind
  them again.
- `replace_defaults = true` starts without any of rex-blood's own shortcuts, except the keys of copy mode.

## Changing a shortcut in the app

**Change Shortcut…** in the command palette opens the list of all shortcuts in Settings. Click one, or select it with
the arrow keys and press Enter, and press the new keys. rex-blood says at once which shortcut has them now. Enter saves
them and Escape leaves everything as it was. To give a shortcut to an action that has none, type its name in the list.

- The first key needs Ctrl or Alt, or it is a function key, or it is held with Shift and types no text. In one of Rex's
  key modes any key will do. Escape, Enter, Backspace and Delete on their own steer the recording, and the desktop keeps
  the Super key, so bind those in the config.
- With no new key pressed yet, Backspace takes the shortcut away, and Delete takes back what you changed. **Take Back
  All…** in the list does so for all of them.
- rex-blood keeps the changes in `state.toml` and never writes `config.toml`. A shortcut from `config.toml` is marked
  Managed. You can't change it in the app, and its keys can't be given to anything else.

## Which shortcut wins

When keys are bound in several places, the first of these wins:

| Order | Bound in | For example |
|---|---|---|
| 1 | `config.toml` | It binds `alt+t` to `pane.zoom`. `Alt+T` zooms the pane everywhere, whatever the others say. |
| 2 | The app | In Settings you gave `Alt+Y` to New Tab. It opens a tab, although Rex's `init.lua` binds it to `pane.zoom`. |
| 3 | Rex's `init.lua` on this computer | It binds `alt+u` to `client.tab.new`, and that of the host to `pane.zoom`. `Alt+U` opens a tab. |
| 4 | Rex's `init.lua` on the host that has the session | It binds `alt+d` to `pane.split.down`. In that host's sessions `Alt+D` splits downwards, not to the right as rex-blood has it. |
| 5 | rex-blood's own shortcuts | Nobody else binds `alt+n`. `Alt+N` makes a session. |

- For a session on this computer, 3 and 4 are the same file. `client.local_rex_config = false` leaves out 3 for sessions
  on other hosts, and so does having no Rex server on this computer.
- Until a server has answered, only 1, 2 and 5 count.
- A Lua function that this computer's Rex config binds to a key runs only in sessions on this computer. In others the
  key goes to the program in the pane.
- Within `config.toml` the later of two bindings with the same keys wins. While Find is open, those with
  `when = "searching"` come before all others.
- A removal in `config.toml` takes the keys from all the others.

## What another host's config can't do

Whoever runs a server elsewhere writes its Rex config. Unless the host is [listed](config.md#hosts-in-detail) with
`remote_control = true`, that config reaches the sessions of its own host and not much more:

| What it wants | From a shortcut | After an action of its own |
|---|---|---|
| Something with its own sessions, tabs and panes | yes | yes, while one of its sessions is on show |
| Paste, open an address, change a setting, import a theme from a file | no | no |
| Anything else in the window, such as going to another host's session, opening or closing a window or choosing a theme | only with Ctrl, Alt or Super, a function key, or in a key mode | no |

- A key that you write with or that moves the cursor therefore never does something outside that host's sessions.
- Diagnostics names each shortcut that was left out. A message says what was left out of an action. An action can ask
  for at most 32 things at once.
- To have such a shortcut all the same, bind it in this computer's `config.toml` or Rex config, which may do anything.
- A shortcut in the host's config that names an action of this computer's Rex config runs the host's own action of that
  name. Only one that you have too, on the same keys, runs this computer's.
- Of one server, 500 shortcuts count, with at most 5 keys each. Its actions can have 16 questions open at once.

## Changing a setting with a shortcut

The official actions called `client.setting` change a setting from a shortcut, `rex do` or Lua, for nearly every setting
that has a counterpart here. The command palette has those that need no number or text. They change it for good, as
Settings does. One that `config.toml` sets stays as it is, and rex-blood says so.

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
| `notifications.activity.sounds` | `notifications.sounds` | true or false |
| `notifications.activity.sound_volume` | `notifications.sound_volume` | 0.05 to 1, in steps of 0.05 |
| `notifications.activity.status_working` | `notifications.working`, `notifications.show_working_in_tabs` | `value`, `notifications`, `tabs` |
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

## rex-blood's own shortcuts

These are the ones on Linux. On a Mac, Cmd takes the place of Alt, and Option+Cmd that of Ctrl+Alt. There full screen is
Ctrl+Cmd+F, the filter of the sidebar is Option+Cmd+F, and those with Ctrl+Shift and a letter don't exist.

You can write the keys in `config.toml` as they are here, or in lower case, with two exceptions. `Alt+Plus` is `alt++`.
`Alt+0` to `Alt+9` are bound by their place on the keyboard, so that they work on every layout: to remove `Alt+1`, write
`alt+[Digit1]`.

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

## The keys of copy mode

They are shortcuts in the mode `copy`, which is on while copy mode is. Change them in Settings, in Rex's `init.lua` as
`copy/KEY`, or in the config:

```toml
[[shortcuts.bindings]]
keys = "j"
action = "pane.copy_mode.move"
args = { to = "down", count = 5 }
mode = "copy"
```

- A number typed before a motion repeats it. `count` in `args` comes before that number.
- Escape and `Ctrl+C` take back one thing at a time: the number or a started command, then the selection, then copy mode
  itself. They need no entry here, and one of your own comes first.
- The characters are found wherever your keyboard has them. `shift+4`, for example, is `$` on any keyboard.
- Outside copy mode these actions do nothing.

| Keys | What it does | Action |
|---|---|---|
| `H`, `Left`, `Backspace` | Move to the Left | `pane.copy_mode.move` with `args = { to = "left" }` |
| `L`, `Right`, `Space` | Move to the Right | `pane.copy_mode.move` with `args = { to = "right" }` |
| `K`, `Up` | Move to the Line Above | `pane.copy_mode.move` with `args = { to = "up" }` |
| `J`, `Down` | Move to the Line Below | `pane.copy_mode.move` with `args = { to = "down" }` |
| `W` | Move to Next Word | `pane.copy_mode.move` with `args = { to = "word_forward" }` |
| `B` | Move to Previous Word | `pane.copy_mode.move` with `args = { to = "word_backward" }` |
| `E` | Move to End of Word | `pane.copy_mode.move` with `args = { to = "word_end" }` |
| `Shift+W` | Move to Next Word Between Spaces | `pane.copy_mode.move` with `args = { to = "big_word_forward" }` |
| `Shift+B` | Move to Previous Word Between Spaces | `pane.copy_mode.move` with `args = { to = "big_word_backward" }` |
| `Shift+E` | Move to End of Word Between Spaces | `pane.copy_mode.move` with `args = { to = "big_word_end" }` |
| `Home` | Move to Line Start | `pane.copy_mode.move` with `args = { to = "line_start" }` |
| `Shift+6` | Move to First Character of the Line | `pane.copy_mode.move` with `args = { to = "line_first_non_blank" }` |
| `Shift+4`, `End` | Move to Line End | `pane.copy_mode.move` with `args = { to = "line_end" }` |
| `Shift+H` | Move to Top of the Screen | `pane.copy_mode.move` with `args = { to = "screen_top" }` |
| `Shift+M` | Move to Middle of the Screen | `pane.copy_mode.move` with `args = { to = "screen_middle" }` |
| `Shift+L` | Move to Bottom of the Screen | `pane.copy_mode.move` with `args = { to = "screen_bottom" }` |
| `Ctrl+U` | Move Half a Page Up | `pane.copy_mode.move` with `args = { to = "half_page_up" }` |
| `Ctrl+D` | Move Half a Page Down | `pane.copy_mode.move` with `args = { to = "half_page_down" }` |
| `Ctrl+B`, `PageUp` | Move a Page Up | `pane.copy_mode.move` with `args = { to = "page_up" }` |
| `Ctrl+F`, `PageDown` | Move a Page Down | `pane.copy_mode.move` with `args = { to = "page_down" }` |
| `Ctrl+Y` | Scroll Up a Line | `pane.copy_mode.move` with `args = { to = "scroll_up" }` |
| `Ctrl+E` | Scroll Down a Line | `pane.copy_mode.move` with `args = { to = "scroll_down" }` |
| `G` | Move to the Top | `pane.copy_mode.move` with `args = { to = "history_top" }` |
| `Shift+G` | Move to the Bottom | `pane.copy_mode.move` with `args = { to = "history_bottom" }` |
| `Shift+[` | Move to Previous Paragraph | `pane.copy_mode.move` with `args = { to = "paragraph_backward" }` |
| `Shift+]` | Move to Next Paragraph | `pane.copy_mode.move` with `args = { to = "paragraph_forward" }` |
| `Shift+5` | Move to Matching Bracket | `pane.copy_mode.move` with `args = { to = "matching_bracket" }` |
| `Shift+Left` | Select to the Left | `pane.copy_mode.move` with `args = { to = "left", select = true }` |
| `Shift+Right` | Select to the Right | `pane.copy_mode.move` with `args = { to = "right", select = true }` |
| `Shift+Up` | Select to the Line Above | `pane.copy_mode.move` with `args = { to = "up", select = true }` |
| `Shift+Down` | Select to the Line Below | `pane.copy_mode.move` with `args = { to = "down", select = true }` |
| `Alt+Shift+Left` | Select to Previous Word | `pane.copy_mode.move` with `args = { to = "word_backward", select = true }` |
| `Alt+Shift+Right` | Select to End of Word | `pane.copy_mode.move` with `args = { to = "word_end", select = true }` |
| `Shift+Home` | Select to Line Start | `pane.copy_mode.move` with `args = { to = "line_start", select = true }` |
| `Shift+End` | Select to Line End | `pane.copy_mode.move` with `args = { to = "line_end", select = true }` |
| `Shift+PageUp` | Select a Page Up | `pane.copy_mode.move` with `args = { to = "page_up", select = true }` |
| `Shift+PageDown` | Select a Page Down | `pane.copy_mode.move` with `args = { to = "page_down", select = true }` |
| `Alt+Shift+Up` | Select to the Top | `pane.copy_mode.move` with `args = { to = "history_top", select = true }` |
| `Alt+Shift+Down` | Select to the Bottom | `pane.copy_mode.move` with `args = { to = "history_bottom", select = true }` |
| `V` | Select Characters | `pane.copy_mode.select` with `args = { mode = "char" }` |
| `Shift+V` | Select Lines | `pane.copy_mode.select` with `args = { mode = "line" }` |
| `Ctrl+V` | Select a Block | `pane.copy_mode.select` with `args = { mode = "block" }` |
| `O` | Swap Ends of Copy Mode Selection | `pane.copy_mode.swap_ends` |
| `Y` | Copy Selection, or the Line When Pressed Twice | `pane.copy_mode.yank` with `args = { lines = true }` |
| `Enter` | Copy Selection of Copy Mode | `pane.copy_mode.yank` |
| `Shift+Y` | Copy Lines in Copy Mode | `pane.copy_mode.yank_lines` |
| `Shift+D` | Copy to Line End in Copy Mode | `pane.copy_mode.copy_to_line_end` |
| `/` | Search Forward | `pane.copy_mode.search` with `args = { direction = "forward" }` |
| `Shift+/` | Search Backward | `pane.copy_mode.search` with `args = { direction = "backward" }` |
| `N` | Next Match | `pane.copy_mode.search_again` with `args = { direction = "same" }` |
| `Shift+N` | Previous Match | `pane.copy_mode.search_again` with `args = { direction = "opposite" }` |
| `F` | Find Character Forward | `pane.copy_mode.find` with `args = { direction = "forward" }` |
| `Shift+F` | Find Character Backward | `pane.copy_mode.find` with `args = { direction = "backward" }` |
| `T` | Find Character Forward, Stop Before It | `pane.copy_mode.find` with `args = { direction = "forward", till = true }` |
| `Shift+T` | Find Character Backward, Stop Before It | `pane.copy_mode.find` with `args = { direction = "backward", till = true }` |
| `;` | Find Character Again | `pane.copy_mode.find_again` with `args = { direction = "same" }` |
| `,` | Find Character Again, Other Way | `pane.copy_mode.find_again` with `args = { direction = "opposite" }` |
| `0` | Add 0 to the Count, or Move to Line Start | `pane.copy_mode.count` with `args = { digit = 0 }` |
| `1` | Add 1 to the Count | `pane.copy_mode.count` with `args = { digit = 1 }` |
| `2` | Add 2 to the Count | `pane.copy_mode.count` with `args = { digit = 2 }` |
| `3` | Add 3 to the Count | `pane.copy_mode.count` with `args = { digit = 3 }` |
| `4` | Add 4 to the Count | `pane.copy_mode.count` with `args = { digit = 4 }` |
| `5` | Add 5 to the Count | `pane.copy_mode.count` with `args = { digit = 5 }` |
| `6` | Add 6 to the Count | `pane.copy_mode.count` with `args = { digit = 6 }` |
| `7` | Add 7 to the Count | `pane.copy_mode.count` with `args = { digit = 7 }` |
| `8` | Add 8 to the Count | `pane.copy_mode.count` with `args = { digit = 8 }` |
| `9` | Add 9 to the Count | `pane.copy_mode.count` with `args = { digit = 9 }` |
| `Q` | Exit Copy Mode | `pane.copy_mode.exit` |
