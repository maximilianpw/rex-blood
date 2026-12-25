# Compared with the official client

This page says how far rex-blood does what the official Rex client for the Mac does, by its documentation for Rex
1.0.1. Each feature has one row, with its actions and its settings. The
[README](../README.md#compared-with-the-official-client) has a short version.

| Section | Done | Partial | Missing |
|---|---|---|---|
| [Hosts](#hosts) | 7 | 2 | 3 |
| [Sessions and sidebar](#sessions-and-sidebar) | 10 | 2 | 3 |
| [Tabs](#tabs) | 5 | 5 | 0 |
| [Panes](#panes) | 11 | 4 | 1 |
| [Closing](#closing) | 6 | 1 | 0 |
| [Status and notifications](#status-and-notifications) | 10 | 5 | 1 |
| [Command palette and menus](#command-palette-and-menus) | 4 | 3 | 0 |
| [Shortcuts](#shortcuts) | 8 | 3 | 0 |
| [Actions in Lua](#actions-in-lua) | 5 | 2 | 1 |
| [Settings](#settings) | 5 | 3 | 1 |
| [Themes](#themes) | 6 | 3 | 6 |
| [Fonts and cursor](#fonts-and-cursor) | 5 | 3 | 3 |
| [Terminal](#terminal) | 7 | 4 | 2 |
| [Links and files](#links-and-files) | 3 | 3 | 1 |
| [Windows](#windows) | 3 | 2 | 6 |
| [Managing the server](#managing-the-server) | 0 | 1 | 9 |
| All 178 | 95 | 46 | 37 |

A partial feature lacks something, and its row says what. After a table come the features that mean nothing on Linux or
for this client. They aren't counted.

The files named after a table test its features. Run them as [development.md](development.md) describes. "Looked at"
means tried in the running window against a real Rex 1.0.1 server. A row says so when no test covers it. What is done or
partial in the README's table was looked at, too.

## Hosts

| Feature | State | Remarks |
|---|---|---|
| SSH hosts, such as `ssh://desk`, and the agent for them | missing | Left out on purpose. Forward the server's socket with `ssh -L` and add that socket as a host. |
| HTTPS hosts, over Tailscale Serve or the Tailscale that Rex has built in | missing | Left out on purpose, because the TLS of this version of Blood is unaudited. A tailnet address over plain HTTP works. |
| An account in the address of a login server, such as `https://root@desk` | missing | Such an address is refused. |
| Hosts in the app and in the config: `client.host.add`, `client.host.remove`, `[[hosts]]` | partial | In the app you can add, rename, move and remove a host and change its address. A host of the config file is changed there, and one that only the Rex server lists is changed on that server. SSH and HTTPS addresses don't work. |
| A host's name alone as its address | partial | It means HTTP on port 7297, and so does an IPv4 address alone. HTTPS isn't tried first, which is left out on purpose. An IPv6 address needs brackets and a port. |
| Unix sockets and plain HTTP, also over a tailnet or another VPN | done | Your own server is there by itself. Add another one by the path of its socket, or by its address and port. |
| Several hosts at once, and changing between them: `client.host.switch` | done | |
| Reconnecting | done | What you type while a pane isn't live is never sent later. Only what you type for a pane that is still opening waits, for at most ten seconds. |
| Connecting and disconnecting: `client.host.connect`, `client.host.disconnect` | done | The first is called Reconnect Host and takes a name or an address. A shortcut without one tries every host that isn't connected, except those that you disconnected. A host that you disconnect stays so in the next window, and its programs run on. |
| Forwarding ports: `client.host.forward_port`, `client.host.close_port_forward` | done | Forward Port… lists the ports that programs on another computer listen on, or takes a number. This computer reaches the port at 127.0.0.1 until the window closes. A `localhost` link in a remote terminal does the same. `rex forward` works on its own. |
| Choosing the server to start with: `rex-blood --server`, `REX_SERVER` | done | Looked at with an address, a socket file and the name of a host in the config. |
| Hosts that `rex hosts` lists | done | Those with only an HTTPS or SSH address are listed as not supported. |

Tests: [app/links](../rex/app/links_tests.blood), [client/connecting](../rex/client/connecting_tests.blood),
[client/forwards](../rex/client/forwards_tests.blood), [client/hosts](../rex/client/hosts_tests.blood),
[client/port_search](../rex/client/port_search_tests.blood),
[client/saved_state](../rex/client/saved_state_tests.blood), [link/pane](../rex/link/pane_tests.blood),
[link/tunnels](../rex/link/tunnels_tests.blood), [link/worker](../rex/link/worker_tests.blood),
[panels/entry](../rex/panels/entry_tests.blood), [panels/hosts](../rex/panels/hosts_tests.blood),
[panels/menus](../rex/panels/menus_tests.blood), [panels/settings_pages](../rex/panels/settings_pages_tests.blood),
[wire/endpoint](../rex/wire/endpoint_tests.blood)

## Sessions and sidebar

| Feature | State | Remarks |
|---|---|---|
| Text size of the sidebar | missing | It is fixed. |
| An icon for a host from `rex.host` | missing | Every host has the same icon, in a colour of its own. |
| What starts again after the server restarts (`terminal.program_resume_changed`) | missing | Nothing shows it. |
| The window as it was left | partial | Its size, the sidebar, the toolbar, the activity view and its order, and folded and disconnected hosts come back. A font size that you changed with keys doesn't. |
| Keeping the width of the panes when the sidebar opens or closes | partial | The window keeps its width and the panes resize. The other way can't be chosen. Looked at. |
| Sessions with their history after rex-blood or the server restarts | done | |
| Hosts, sessions and tabs in the sidebar, and folding them: `session.collapse`, `session.expand`, `session.collapse_others` | done | What is folded is remembered. A folded session shows how many tabs it has and the most urgent status among them. Sessions fold while the tabs are in the sidebar. |
| Filter: `client.sidebar.filter.focus` | done | Alt+Shift+F or the search button. It goes by the names of tabs, sessions and hosts, and Enter goes to the chosen row. |
| Showing the sidebar, and its width: `client.sidebar.toggle`, `sidebar.open`, `sidebar.width` | done | Alt+/ or Ctrl+Shift+B. Drag the sidebar's edge to change the width or to close it. A double click on the edge resets it. |
| Dragging sessions and hosts into another order | done | The server keeps the order of its sessions, and one that another client sets is followed. rex-blood remembers the order of the hosts. |
| Going to a session: `session.select`, `session.next`, `session.previous`, `session.refresh` | done | Alt+R refreshes. For the list of sessions see [Command palette and menus](#command-palette-and-menus). |
| New session: `session.new`, `session.new.on_host` | done | Alt+N and Ctrl+Alt+N. |
| Renaming a session: `session.rename` | done | |
| Back and forward through the panes that you were in: `client.navigate.back`, `client.navigate.forward` | done | Ctrl+Alt+[ and Ctrl+Alt+], or the side buttons of the mouse, also where a program follows the mouse. |
| Showing what other clients change in sessions, tabs and panes | done | When the server had to leave out events (`event_dropped`), every status is read again. |

Tests: [app/commands](../rex/app/commands_tests.blood),
[app/config/state_file](../rex/app/config/state_file_tests.blood), [app/filter](../rex/app/filter_tests.blood),
[app/pointer](../rex/app/pointer_tests.blood), [app/settings](../rex/app/settings_tests.blood),
[app/sidebar](../rex/app/sidebar_tests.blood), [chrome/sidebar](../rex/chrome/sidebar_tests.blood),
[client/commands](../rex/client/commands_tests.blood), [client/connecting](../rex/client/connecting_tests.blood),
[client/hosts](../rex/client/hosts_tests.blood), [client/navigation](../rex/client/navigation_tests.blood),
[client/pending_changes](../rex/client/pending_changes_tests.blood),
[client/terminal_facts](../rex/client/terminal_facts_tests.blood), [link/pane](../rex/link/pane_tests.blood),
[panels/entry](../rex/panels/entry_tests.blood)

Doesn't apply: starting programs again by the resume rules (OSC 7577), which the server does alone, whichever client
is connected.

## Tabs

| Feature | State | Remarks |
|---|---|---|
| Place of the tabs: `tabs.position`, `client.tab_style.toggle` | partial | In a sidebar on the left or on top, not below or on the right. Alt+Shift+S changes between the two. Looked at: the shortcut. |
| Hiding the toolbar: `client.toolbar.toggle`, `client.toolbar.reveal` | partial | Whether it is hidden is remembered. A hidden one can be revealed for three seconds, but it can't show on hover. |
| Icons of programs: `tabs.icon_count`, `tabs.icon_color` | partial | Up to five on top and three in the sidebar. Programs of a kind share an icon: all agents look alike, and unknown programs get the terminal's. Panes whose programs share an icon show it once, not one each. There is no theme for the icons of shells. |
| Tabs that fill the space: `tabs.fill_width` | partial | Two or more tabs on top share the whole width. A tab alone keeps its background, which the official client leaves out. |
| Folder for new tabs and panes: `tabs.new_tab_directory` | partial | One with `~` is ignored on another host until a terminal there has told where home is. |
| Tab bar with a close button, middle click, renaming and a menu | done | Tabs shrink, and the wheel steps through those that don't all fit. |
| New tab, and going to a tab: `client.tab.new`, `client.tab.next`, `client.tab.previous`, `client.tab.goto` | done | Alt+T, Ctrl+Tab, Ctrl+Shift+Tab, and Alt+1 to Alt+9. Alt+9 is the last tab. |
| Moving a tab, also by dragging: `client.tab.move`, `client.tab.move.backward`, `client.tab.move.forward`, `client.tab.move_to_previous_session`, `client.tab.move_to_next_session` | done | It can go to another session of the same host. Drop it on that session in the sidebar. |
| Names of tabs and panes: `client.tab.rename`, `pane.rename`, `tabs.prefer_generated_titles` | done | A tab is called what you called it, or else after what runs in it. |
| Startup command for new terminals: `terminal.startup_command` | done | It is for this computer only. |

Tests: [app/commands](../rex/app/commands_tests.blood), [app/intents](../rex/app/intents_tests.blood),
[app/program_icons](../rex/app/program_icons_tests.blood), [app/reveal](../rex/app/reveal_tests.blood),
[chrome/bar](../rex/chrome/bar_tests.blood), [chrome/drag](../rex/chrome/drag_tests.blood),
[chrome/icon](../rex/chrome/icon_tests.blood), [chrome/sidebar](../rex/chrome/sidebar_tests.blood),
[chrome/tabs](../rex/chrome/tabs_tests.blood), [client/commands](../rex/client/commands_tests.blood),
[client/creating](../rex/client/creating_tests.blood), [client/pane_commands](../rex/client/pane_commands_tests.blood),
[client/rows](../rex/client/rows_tests.blood), [panels/menus](../rex/panels/menus_tests.blood),
[panels/panels](../rex/panels/panels_tests.blood)

## Panes

| Feature | State | Remarks |
|---|---|---|
| Corner for minimised panes | missing | They are always at the bottom right. |
| Outline of the focused pane: `panes.highlight_active`, `panes.highlight_color` | partial | Off by default. It is drawn when a tab shows several panes, and a focused floating pane has it either way. It has no setting for its opacity and no animation. |
| Fading the other panes: `panes.fade_inactive`, `panes.inactive_opacity`, `panes.fade_inactive_headers` | partial | On by default. The opacity of their surface has no setting of its own. |
| Padding: `panes.padding`, `panes.padding_vertical` | partial | 0 to 32 pixels, 8 by default. `panes.padding_vertical` also applies above the text when the pane has a header. |
| Padding in the colours of a program: `panes.fill_padding` | partial | On, like the Mac's Automatic, or off. There is no Always, and a header always has the theme's colour. |
| Splitting: `pane.split`, `pane.split.left`, `pane.split.right`, `pane.split.up`, `pane.split.down`, `pane.split.auto` | done | Alt+Shift with an arrow, Alt+D, Alt+Shift+D and Alt+Enter. The server lays the splits out. |
| Sizes of splits: `pane.resize`, `pane.balance`, `panes.autobalance` | done | Drag a divider, or double-click it to make both sides equal. By default splits are evened out when a pane opens or closes, unless you moved a divider. |
| Focus: `pane.focus`, `pane.focus.left`, `pane.focus.right`, `pane.focus.up`, `pane.focus.down`, `pane.focus_next`, `pane.focus_previous`, `panes.focus_follows_mouse` | done | Ctrl+Alt with an arrow, Alt+] and Alt+[, or a click on the pane or its header. By default the focus doesn't follow the mouse. |
| Moving a pane, also by its header: `pane.move`, `pane.move.left`, `pane.move.right`, `pane.move.up`, `pane.move.down`, `pane.move_to_tab`, `pane.move_to_new_tab` | done | Ctrl+Alt+Shift with an arrow changes places with the neighbour. A header can be dropped near an edge of another pane to split that one, in its middle to change places, or on another tab of the session. Escape or the right button leaves the pane where it was. |
| Zoom: `pane.zoom` | done | Alt+Shift+Enter. |
| Floating panes: `pane.float`, `pane.new_floating`, `pane.minimize_floating`, `pane.minimize_all_floating` | done | Ctrl+Alt+Enter floats a pane. Ctrl+Alt+M minimises it, or brings back the last one when none is on show, and Ctrl+Alt+Shift+Enter minimises them all. Drag the header to move one, and an edge or a corner to size it. |
| Headers: `panes.headers`, `client.pane_headers.toggle`, `client.pane_header.reveal` | done | Always, on hover, hidden, or `auto`, the default, which leaves the header out when a pane is alone. |
| Space around panes: `panes.density` | done | Compact by default. |
| One client decides the size of a pane | done | A small sign in the lower right corner says that another client does. Click it to size the pane here. |
| Blocks that aren't terminals | done | Their pane shows the name of their kind. |
| Copying the ID of a pane: `pane.copy_id` | done | Called Copy Pane ID. |

Tests: [app/commands](../rex/app/commands_tests.blood), [app/pane_drag](../rex/app/pane_drag_tests.blood),
[app/picture](../rex/app/picture_tests.blood), [app/pointer](../rex/app/pointer_tests.blood),
[app/reveal](../rex/app/reveal_tests.blood), [chrome/pane_drag](../rex/chrome/pane_drag_tests.blood),
[client/creating](../rex/client/creating_tests.blood), [client/input](../rex/client/input_tests.blood),
[client/pane_commands](../rex/client/pane_commands_tests.blood), [client/panes](../rex/client/panes_tests.blood),
[look/metrics](../rex/look/metrics_tests.blood), [look/palette](../rex/look/palette_tests.blood),
[model/layout](../rex/model/layout_tests.blood), [panels/panels](../rex/panels/panels_tests.blood),
[screen/padding](../rex/screen/padding_tests.blood)

## Closing

| Feature | State | Remarks |
|---|---|---|
| Close: `client.close` | partial | Alt+W closes an open panel, the pane or the tab, but never the window. |
| Closing a pane, a tab or a session: `pane.close`, `client.tab.close`, `session.close` | done | Ctrl+Alt+W closes the tab. |
| Closing all others: `pane.close_others`, `client.tab.close_others` | done | |
| Question before closing: `closing.confirm` | done | By default it asks while a program works, waits or has just finished, and also about programs that report no status, such as vim. The shortcut that asked, pressed again, says yes. |
| Undo: `session.undo_close`, `closing.undo` | done | The message about what closed has an Undo button for six seconds. Alt+Shift+T works for one minute, or as long as `closing.undo` says, at most ten. Rex servers older than 1.0.2 keep what was closed for a minute at most. |
| Closing the last tab: `tabs.closing_last` | done | The session closes with it by default, also when its last program ends. With `keep_session` it stays, without a tab. |
| Closing the window: `client.window.close` | done | Alt+Shift+W. Everything runs on. |

Tests: [app/commands](../rex/app/commands_tests.blood), [app/notices](../rex/app/notices_tests.blood),
[chrome/bar](../rex/chrome/bar_tests.blood), [client/closing](../rex/client/closing_tests.blood),
[client/commands](../rex/client/commands_tests.blood), [client/creating](../rex/client/creating_tests.blood),
[client/pane_commands](../rex/client/pane_commands_tests.blood), [panels/entry](../rex/panels/entry_tests.blood),
[panels/menus](../rex/panels/menus_tests.blood), [panels/panels](../rex/panels/panels_tests.blood)

## Status and notifications

| Feature | State | Remarks |
|---|---|---|
| Sounds and their volume | missing | Nothing makes a sound, not even through the desktop's notifications. |
| Status on tabs (OSC 7501 and OSC 9;4): `notifications.show_in_tabs`, `notifications.show_working_in_tabs` | partial | A label such as Needs input, Error or Done, or a coloured dot where there is no room. A spinner while a program works, and a line for progress. What a program says shows in the tab's tooltip and in the activity view, not on the tab itself. Blocked tabs aren't animated. |
| Choosing what to notify about: `notifications.working`, `notifications.blocked`, `notifications.error`, `notifications.done` | partial | Each turns only the notification on or off. The mark on the tab has no switch of its own, and there is no sound. |
| Bell: `terminal.bell` | partial | A hidden tab says Bell. There is no sound or notification, and the window doesn't ask for attention. |
| Messages in the window: `client.notice.dismiss` | partial | They go away by themselves, errors after 15 seconds. Alt+Shift+period dismisses the newest one first. They are always at the top right. |
| List of active programs: `pane.view_activity` | partial | There is no such action. The activity view and Go to Anything list the same programs. |
| Activity view: `client.sidebar.activity.toggle`, `client.sidebar.activity.by_session`, `client.sidebar.activity.by_priority`, `sidebar.idle_in_activity` | done | Alt+period lists every program that reports its status, on every host. The window remembers the order that you chose. Idle programs are at the end, and the setting leaves them out. |
| Status of sessions, folded hosts and minimised panes | done | A minimised pane shows a coloured dot or a spinner, without the label. |
| Count of the tabs that need you, and going to the next one: `client.activity.next` | done | |
| Desktop notifications: `notifications.desktop`, `notifications.program_messages` | done | For blocked, failed and finished programs, and for messages that programs send. They also tell about hidden tabs while the window is in front, and go away once you saw the tab. The first setting turns off both. |
| Clicking a notification brings you to the pane | done | The window comes forward only if the notification program hands over an activation token. |
| Muting a tab: `client.tab.mute` | done | From the palette. The tab stays muted until you unmute it, also in the next window. |
| Marking a tab as unread: `client.tab.unread` | done | Ctrl+Alt+U. |
| Several status records in one terminal (IDs of OSC 7501) | done | A pane shows only the most pressing of its records. |
| Status that was reported before the window opened | done | |
| Not trusting what programs send: control characters, markup, floods of notifications | done | |

Tests: [app/activity](../rex/app/activity_tests.blood), [app/app](../rex/app/app_tests.blood),
[app/notices](../rex/app/notices_tests.blood), [chrome/tip](../rex/chrome/tip_tests.blood),
[chrome/view_state](../rex/chrome/view_state_tests.blood), [client/attention](../rex/client/attention_tests.blood),
[client/hosts](../rex/client/hosts_tests.blood), [client/notifications](../rex/client/notifications_tests.blood),
[client/rows](../rex/client/rows_tests.blood), [client/terminal_facts](../rex/client/terminal_facts_tests.blood),
[desktop/clean_text](../rex/desktop/clean_text_tests.blood), [model/notice](../rex/model/notice_tests.blood),
[model/status](../rex/model/status_tests.blood), [panels/sessions](../rex/panels/sessions_tests.blood)

Doesn't apply: the badge on the Dock icon, because Linux has no Dock. The toolbar and the sidebar count the tabs that
need you.

## Command palette and menus

| Feature | State | Remarks |
|---|---|---|
| Actions that need an argument in the palette | partial | The palette asks for a tab's number, a key or an address. It leaves out settings that take a number or text, such as the font size. |
| Moving in lists: `client.list.next`, `client.list.previous` | partial | The arrows and Ctrl with N, P, J or K move. The two actions are missing, so other keys can't be bound, and Ctrl+J and Ctrl+K can't be turned off. |
| Tooltips | partial | Icon buttons, statuses, shortcuts and cut-off names are explained, but not the buttons of the find bar or names cut off in pane headers. |
| Command palette: `client.palette.toggle` | done | Alt+Shift+P or Ctrl+Shift+P. |
| Go to Anything: `pane.go_to` | done | Alt+P lists sessions, panes and agents, but none of a host that is offline. The Mac's New quick switcher, which needs developer mode, does the same. |
| List of sessions with their status: `session.switch` | done | Alt+K. |
| Menus of hosts, sessions, tabs, panes and the sidebar | done | A right click on a pane's header opens the pane's menu, too. |

Tests: [app/pointer](../rex/app/pointer_tests.blood), [chrome/tip](../rex/chrome/tip_tests.blood),
[client/commands](../rex/client/commands_tests.blood), [client/connecting](../rex/client/connecting_tests.blood),
[panels/go_to_anything](../rex/panels/go_to_anything_tests.blood), [panels/menus](../rex/panels/menus_tests.blood),
[panels/palette](../rex/panels/palette_tests.blood), [panels/panels](../rex/panels/panels_tests.blood),
[panels/sessions](../rex/panels/sessions_tests.blood)

## Shortcuts

| Feature | State | Remarks |
|---|---|---|
| The Mac's default shortcuts, with Alt for Cmd and Ctrl+Alt for Option+Cmd | partial | Alt+Y does nothing. Ctrl+Alt+F is full screen, so the filter has Alt+Shift+F. Insert Path has Ctrl+Alt+I. Alt with Left and Right goes to the ends of the line, like Cmd on the Mac, so Ctrl with them goes by words. `shortcuts.replace_defaults` starts without all of them. |
| How keys are written | partial | `[KeyA]` is the place on the keyboard on any layout. There are no names for Caps Lock, for keys that only some keyboards have, such as `[IntlRo]`, or for the keypad, except for `[NumpadBegin]`. |
| A Lua function on a key or a sequence | partial | A function in this computer's `init.lua` doesn't run in sessions on other hosts. An action of your own does. |
| Adding and removing shortcuts: `rex.bind`, `rex.unbind`, `rex.bindings`, `rex.modes`, `shortcuts.bindings`, `shortcuts.removals` | done | The functions are for Rex's `init.lua`, and the first two also work in rex-blood's own. The settings are for `config.toml`. When a config changes, the shortcuts change with it. |
| Which shortcut wins | done | `config.toml` wins, then what you changed in the app, then Rex's `init.lua`, then rex-blood's own shortcuts. |
| Changing a shortcut in the app: `client.shortcuts.edit` | done | Change Shortcut… lists them all. Choose one, press its new keys and Enter. One that `config.toml` sets, or with the Super key, has to be changed there. |
| Sequences of two or more keys | done | Keys can be bound both alone and as the start of a sequence. The Shortcuts and Diagnostics pages of the settings warn about it. |
| Key modes, also exclusive ones: `client.mode.enter`, `client.mode.exit`, `client.mode.exit_all`, `rex.mode`, `shortcuts.modes` | done | |
| Hints about the keys that can follow: `client.key_hints.show`, `shortcuts.show_hints` | done | They appear by themselves when a sequence starts. With the setting off the action shows them on request, and a key mode still shows its name. |
| Sending keys: `pane.send_key`, `client.key.forward` | done | Alt+Backspace, Alt+Left and Alt+Right send Ctrl+U, Ctrl+A and Ctrl+E. |
| Finding actions: `rex -C LABEL actions`, `rex keymap` | done | The label is the computer's name, or `client.label`. |

Tests: [app/picture](../rex/app/picture_tests.blood), [client/keymaps](../rex/client/keymaps_tests.blood),
[client/pane_commands](../rex/client/pane_commands_tests.blood),
[config/state/shortcut_changes](../rex/config/state/shortcut_changes_tests.blood),
[keys/layout](../rex/keys/layout_tests.blood), [keys/matcher](../rex/keys/matcher_tests.blood),
[keys/resolve](../rex/keys/resolve_tests.blood), [keys/table](../rex/keys/table_tests.blood),
[panels/shortcut_recording](../rex/panels/shortcut_recording_tests.blood), [wire/keymap](../rex/wire/keymap_tests.blood)

Doesn't apply: the Option key, which sends Alt or types characters. Here Alt always sends Alt, and AltGr types the
characters of the keyboard layout.

## Actions in Lua

| Feature | State | Remarks |
|---|---|---|
| Telling Lua hooks about copied text: `terminal.selection_copied` | missing | Selecting text here isn't reported to the server. |
| Telling Lua hooks about links: `terminal.url_clicked` | partial | Links that the server reports as clicked open, but a click in rex-blood itself never reaches the hooks. |
| Lists to pick from: `rex.ui.pick` | partial | In a list with several choices, Tab ticks an item and Enter confirms. With nothing ticked, Enter answers with the chosen row instead of an empty list. Tick and untick one for that. |
| Actions of `init.lua` on keys and in the palette | done | The palette asks for each required argument in turn. Optional ones are left out. |
| Actions that an action queues: `rex.client.queue` | done | Every action that rex-blood has can be queued. For another one, such as moving copy mode's cursor, a message says that rex-blood can't do it. |
| Asking for text: `rex.ui.input` | done | Questions that arrive together are asked one after the other. Only one from another computer names its host. Without a label from the script the button says Continue. |
| Calls to other hosts: `rex.server` | done | Only actions on this computer may make them. |
| Running actions from outside: `rex do`, `client.perform`, `client.remote_control`, `remote_control` of a host | done | This computer's server may do it unless that is turned off. Any other host has to be allowed first: with a switch on the Hosts page for a host added in the app, or with `remote_control = true` in the config file. A host that only the Rex server lists has to be added first. |

Tests: [client/keymaps](../rex/client/keymaps_tests.blood), [client/links](../rex/client/links_tests.blood),
[client/prompts](../rex/client/prompts_tests.blood), [client/remote_actions](../rex/client/remote_actions_tests.blood),
[client/server_actions](../rex/client/server_actions_tests.blood),
[panels/arguments](../rex/panels/arguments_tests.blood), [panels/palette](../rex/panels/palette_tests.blood),
[panels/question](../rex/panels/question_tests.blood)

Doesn't apply:

- the events for scripts (`rex.on`), which the server runs, whichever client is connected.
- `terminal.size_changed`, because the size comes with the output of the terminal.

## Settings

| Feature | State | Remarks |
|---|---|---|
| Opening Rex at login | missing | The autostart of your desktop does it. |
| Settings as actions: `client.setting` | partial | 43 of the 88 work: from a shortcut, `rex do` or Lua, and from the palette if they need no number or text. [shortcuts.md](shortcuts.md#changing-a-setting-with-a-shortcut) lists them. |
| Previews of the font, the cursor and the selection | partial | The settings show no sample, but each change shows at once in the terminals behind them. Looked at. |
| Diagnostics: `client.diagnostics` | partial | Alt+Shift+comma shows the problems with configs, shortcuts and connections. Versions and hosts are on the Hosts page and in the report that you can copy. There are no logs. |
| Settings in the app and in a file: `client.settings` | done | Alt+comma or Ctrl+comma opens them. A setting in `config.toml`, or in rex-blood's own `init.lua`, wins and is marked Managed. |
| Name of this client: `client.label` | done | Servers that are connected hear a new name at once, the others when they are back. |
| Reading the config again: `client.config.reload` | done | It reads rex-blood's config and this computer's `init.lua`. For the `init.lua` of another host, run `rex config reload` there. |
| Copying the path of Rex's config: `client.config.copy_path` | done | The path of rex-blood's own config has an action of its own. Looked at. |
| Copying versions and debug info: `client.version.copy`, `client.debug.copy` | done | The debug info names no host, session or program. |

These actions, each after `client.setting.`, are missing. rex-blood doesn't have the settings, except for the folder
of new tabs: `interface.appearance.tint`, `interface.toolbar.auto_hide_toolbar`, `interface.tabs.shell_icon_theme`,
`interface.window.sidebar_text_size`, `interface.window.window_width`, `interface.window.sidebar_swipe`,
`interface.pane_padding.program_background`, `interface.active_panes.active_border_opacity`,
`interface.active_panes.active_border_animation`, `interface.inactive_panes.surface_opacity`,
`interface.keyboard_trackpad.use_gestures`, `interface.animation.style`, `themes.light.extended_palette`,
`themes.dark.extended_palette`, `terminal.typography.style`, `terminal.advanced_fonts.character_spacing`,
`terminal.advanced_fonts.bold_italic`, `terminal.advanced_fonts.synthesize`, `terminal.colors.palette`,
`terminal.colors.display_p3`, `terminal.cursor.interval`, `terminal.cursor.shaders`, `terminal.cursor.shader`,
`terminal.scrolling.smooth`, `terminal.resizing.smooth`, `terminal.selection.play_animation_on_copy`,
`terminal.selection.foreground`, `terminal.selection.background`, `terminal.selection.corners`,
`terminal.new_sessions.default_folder`, `notifications.overview.position`, `notifications.activity.sounds`,
`notifications.activity.sound_volume`, `remote_hosts.ssh.agent`, `remote_hosts.ssh.custom_path`,
`developer.mode.enabled`, `developer.experimental.terminal_anchor`, `developer.experimental.new_quick_switcher`.

Tests: [app/commands](../rex/app/commands_tests.blood), [app/settings](../rex/app/settings_tests.blood),
[client/commands](../rex/client/commands_tests.blood), [client/saved_state](../rex/client/saved_state_tests.blood),
[client/shortcut_problems](../rex/client/shortcut_problems_tests.blood),
[config/settings](../rex/config/settings_tests.blood),
[config/state/one_setting](../rex/config/state/one_setting_tests.blood),
[keys/setting_actions](../rex/keys/setting_actions_tests.blood),
[panels/diagnostics](../rex/panels/diagnostics_tests.blood), [panels/panels](../rex/panels/panels_tests.blood),
[panels/settings_pages](../rex/panels/settings_pages_tests.blood)

Doesn't apply:

- updates of the app and their channel (`client.update`), because your package manager updates it.
- the app icon and where it shows, and starting without a window.
- asking for system permissions (`client.permissions`).
- settings in Rex's own `init.lua` (`rex.set`), which the server applies itself. Those of rex-blood go into its own
  `init.lua`.
- the seven `client.setting` actions for the Mac alone: `notifications.activity.dock_badge`,
  `interface.app_icon.selection`, `interface.app_icon.show_app_icon`, `interface.launch.show_window`,
  `interface.appearance.style`, `terminal.keyboard.option` and `terminal.advanced_fonts.smoothing`.

## Themes

| Feature | State | Remarks |
|---|---|---|
| A window without the theme's colours | missing | The window always takes the colours of the theme, which is also the Mac's default. |
| Blur behind the window, and light along its edges | missing | Some compositors, such as Hyprland, can blur what is behind a see-through window themselves. |
| One switch for the background and the inactive look of the window | missing | Each of these settings counts by itself. |
| Colours 16 to 255 from the theme | missing | A theme has 16 colours here. The others are always those of xterm. |
| Text in the theme's colours alone | missing | Programs always get exactly the RGB and extended colours that they ask for. |
| Display P3 | missing | Colours are always read as sRGB, which is also the Mac's default. |
| Theme editor | partial | A theme is a file that you write, copy or delete yourself, and changes show within a second. |
| Bright colours for bold text: `terminal.bold_is_bright` | partial | On or off for every theme. It can't be limited to light or to dark themes. |
| Look of a window behind another one: `panes.fade_headers_in_inactive_window` | partial | Only the pane headers dim, which can be turned off. Looked at. |
| Light and dark: `appearance.mode`, `client.appearance.switch_mode` | done | The window can also follow the desktop, which is the default. |
| Choosing themes: `appearance.light_theme`, `appearance.dark_theme`, `client.theme.change` | done | Any built-in theme or a file of your own, with a preview. The default for dark is Catppuccin Mocha instead of Merino Dark. |
| Importing a theme: `client.theme.import` | done | Reads a Ghostty or iTerm2 file, or asks for one, and uses it at once. The copy in rex-blood's own folder is a Ghostty theme with 16 colours. |
| Colours of the terminal: `appearance.terminal_theme` | done | Programs that ask for the colours get these. |
| Better contrast: `appearance.improve_contrast` | done | |
| Transparency: `appearance.background_opacity` | done | From 0 to 1. |

Tests: [app/config/theme_files](../rex/app/config/theme_files_tests.blood),
[app/settings](../rex/app/settings_tests.blood), [chrome/paint](../rex/chrome/paint_tests.blood),
[client/panes](../rex/client/panes_tests.blood), [look/theme_file](../rex/look/theme_file_tests.blood),
[panels/themes](../rex/panels/themes_tests.blood), [screen/view](../rex/screen/view_tests.blood)

Doesn't apply:

- the Glass style, which is a material of macOS.
- saturation and brightness of the desktop behind the window, which a window on Wayland can't change.

## Fonts and cursor

| Feature | State | Remarks |
|---|---|---|
| Space between characters | missing | Characters always have the font's own width. |
| Cursor with rounded corners or smooth movement | missing | It always has square corners and jumps from cell to cell. |
| Cursor shaders | missing | |
| Font weight and faces: `font.weight`, `font.bold_weight` | partial | Weights from 100 to 900, and any other number becomes the nearest of those. No face can be chosen by its name, for ordinary, bold, italic or bold italic text, nor a width such as Condensed. |
| Bold and italic styles | partial | A font without italics is slanted automatically, and one without bold gets no imitation. Neither the imitation nor bold and italic text can be turned off. Looked at. |
| Blinking cursor: `terminal.cursor_blink` | partial | Three fixed speeds, and off by default. It stops a minute after the last key. |
| Font and its size: `font.family`, `font.size`, `client.font.increase`, `client.font.decrease`, `client.font.reset` | done | The settings list the installed fonts, monospaced ones first, and also take a name. A point is 1/72 inch, so the same number looks larger than on a Mac. Alt with =, - and 0, or Ctrl and the wheel, changes the size until the window closes. `terminal.ctrl_scroll_resizes_font` turns the wheel off. Looked at: the shortcuts and the wheel. |
| Line height: `font.line_height` | done | From 0.8 to 2 times the font's own height. Looked at. |
| Ligatures: `font.ligatures` | done | On by default, for fonts that have them. Looked at. |
| Fallback fonts: `font.fallbacks` | done | Emoji come from a colour font first, whatever the list says. Looked at. |
| Shape of the cursor: `terminal.cursor_style`, `terminal.cursor_force`, `terminal.cursor_thickness` | done | A program can choose another shape, unless you force yours. |

Tests: [app/window/fonts](../rex/app/window/fonts_tests.blood),
[panels/settings_pages](../rex/panels/settings_pages_tests.blood), [screen/cursor](../rex/screen/cursor_tests.blood),
[screen/screen](../rex/screen/screen_tests.blood), [screen/view](../rex/screen/view_tests.blood)

Doesn't apply: font smoothing, which is macOS's own way to draw thicker text. The edges of text are always smooth
here.

## Terminal

| Feature | State | Remarks |
|---|---|---|
| Text at the bottom of a pane | missing | It is always at the top, which is also the Mac's default. |
| Smooth resizing | missing | Text keeps its old width until the server has answered, so it lags behind while you drag. |
| Scrolling through the history: `client.scroll.page_up`, `client.scroll.page_down`, `client.scroll.lines`, `client.scroll.pages`, `client.scroll.top`, `client.scroll.bottom`, `terminal.scroll_multiplier` | partial | Alt or Shift with PageUp and PageDown, Alt with Home and End, or the scrollbar. Text moves by whole lines, which is also the Mac's default. It can't scroll smoothly by pixels. |
| Look of a selection | partial | Only `selection-foreground` and `selection-background` in a theme file of your own set its colours. Its corners are square, and nothing on the screen confirms a copy. |
| Copy mode: `pane.copy_mode.enter`, `pane.copy_mode.exit` | partial | Alt+Shift+C enters it, and Escape and q leave. Its keys are those of vi, as on the Mac, and come before shortcuts with the same keys. They can't be changed or run as actions: `move`, `select`, `swap_ends`, `yank`, `copy_to_line_end`, `search`, `search_again`, `find`, `find_again` and `count` of `pane.copy_mode` are missing. |
| Images | partial | Kitty graphics, still and animated. Sixel pictures aren't drawn, as in the server's own library. |
| Selecting, copying and pasting: `pane.select_all`, `pane.copy`, `pane.paste`, `clipboard.copy_on_select`, `clipboard.trim_paste` | done | Alt+A, Alt+C and Alt+V, or Ctrl+Shift+C and Ctrl+Shift+V. A single line is pasted without the line break at its end. Alt and drag selects a block, and Shift and click extends the selection. The middle mouse button pastes selected text, whatever the setting says. |
| Programs that use the clipboard (OSC 52): `clipboard.write`, `clipboard.read` | done | Only the one in the focused pane may. Each setting allows it, asks first or refuses. |
| Mouse for programs | done | Shift keeps the mouse for selecting text. |
| Telling programs about the focus (DEC 1004) | done | |
| Search: `client.find.open`, `client.find.next`, `client.find.previous` | done | Alt+F or Ctrl+Shift+F opens it, and Alt+G and Alt+Shift+G step while it is open. The rest of the terminal isn't dimmed. |
| Titles, the directory and prompts: `client.prompt.previous`, `client.prompt.next` | done | Alt+Up and Alt+Down go from prompt to prompt. |
| Compose key, dead keys and input methods | done | Text being composed shows in the terminal, in Find, in panels and in the sidebar's filter. Tried with fcitx5. |

Tests: [app/clipboard](../rex/app/clipboard_tests.blood), [app/input](../rex/app/input_tests.blood),
[app/keyboard](../rex/app/keyboard_tests.blood), [client/clipboard](../rex/client/clipboard_tests.blood),
[client/keymaps](../rex/client/keymaps_tests.blood), [client/panes](../rex/client/panes_tests.blood),
[look/theme_file](../rex/look/theme_file_tests.blood), [native/agreement](../rex/native/agreement_tests.blood),
[native/pictures](../rex/native/pictures_tests.blood), [screen/copy_mode](../rex/screen/copy_mode_tests.blood),
[screen/copy_session](../rex/screen/copy_session_tests.blood), [screen/images](../rex/screen/images_tests.blood),
[screen/pointer](../rex/screen/pointer_tests.blood), [screen/screen](../rex/screen/screen_tests.blood),
[screen/scrollbar](../rex/screen/scrollbar_tests.blood), [screen/scrolling](../rex/screen/scrolling_tests.blood),
[screen/search](../rex/screen/search_tests.blood), [screen/selection](../rex/screen/selection_tests.blood)

## Links and files

| Feature | State | Remarks |
|---|---|---|
| Trusted links | missing | The question about a link offers only Open and Cancel, so there is no list of links to trust. |
| Sending files, also by pasting an image or dropping files: `pane.insert_file` | partial | A terminal on this computer gets the paths of the files themselves, folders too. For another host up to 16 files at once are uploaded first, and that host types their paths. Folders are refused there. |
| Downloading files | partial | A click on a link to a file on another host downloads and opens it, with progress and Cancel. No command downloads a file by its path. |
| Go to Directory: `pane.go_to_directory` | partial | It changes the folder of the shell in the pane, but can't open one in a new tab. |
| Links to pages and apps: `terminal.links_open_apps`, `client.url.open` | done | OSC 8 and plain addresses. Ctrl+click opens a link, and while Ctrl is held a line shows where it leads. The pane's menu opens or copies it, but not a plain path. Web and mail links open at once. The setting is about all others, and asks first by default. |
| Links to files: `terminal.links_open_files` | done | Files on this computer open after a question, which the setting changes. Those on other hosts are downloaded first. |
| Insert Path: `pane.insert_path`, `terminal.recent_paths` | done | Ctrl+Alt+I. The paths used last come first. |

Tests: [app/links](../rex/app/links_tests.blood), [app/panel_actions](../rex/app/panel_actions_tests.blood),
[app/pointer](../rex/app/pointer_tests.blood), [app/transfers](../rex/app/transfers_tests.blood),
[client/directories](../rex/client/directories_tests.blood), [panels/folders](../rex/panels/folders_tests.blood),
[panels/menus](../rex/panels/menus_tests.blood), [screen/links](../rex/screen/links_tests.blood),
[transfer/transfer](../rex/transfer/transfer_tests.blood)

Doesn't apply: inserting from the photo library and Quick Look (`pane.insert_photo`, `client.quick_look`), which exist
only on the Mac.

## Windows

| Feature | State | Remarks |
|---|---|---|
| A tab in a window of its own: `client.tab.move_to_new_window` | missing | No action sends a tab to another window, and it can't be torn off. |
| Animations | missing | Panes and the sidebar move at once. |
| Touchpad gestures for the sidebar and for zooming a pane | missing | They aren't read. |
| Screen readers | missing | Every control has a name, but the window library's bridge to screen readers is switched off. |
| Showing and hiding Rex from any app: `client.visibility.toggle` | missing | This is left to the compositor, such as with a special workspace. |
| Closing the drop-down terminal when it loses the focus | missing | It stays until you press its key again. |
| Drop-down terminal: `client.quick_terminal.toggle` | partial | There is no such action. The compositor shows and hides an ordinary window by a key of its own and decides its edge, size and display, as [desktop.md](desktop.md#a-drop-down-terminal) describes for Hyprland and Sway. Looked at in both. |
| Host and look of the drop-down terminal | partial | `--server` gives it a host, and `--config` a file with its own look, such as `panes.headers`, `panes.density` and `appearance.background_opacity`. The app has no settings for it. Looked at. |
| New window: `client.window.new` | done | Alt+Shift+N. The new window is a process of its own and begins with the same session. |
| Full screen: `client.window.fullscreen.toggle` | done | Ctrl+Alt+F. Looked at. |
| Title of the window | done | With more than one host it names the host, too. |

Tests: [app/commands](../rex/app/commands_tests.blood), [app/picture](../rex/app/picture_tests.blood)

Doesn't apply: hiding the drop-down terminal while the screen is shared, which on Wayland only the compositor can do.

## Managing the server

| Feature | State | Remarks |
|---|---|---|
| Restarting or updating a server: `client.server.restart` | missing | It has to be restarted from a terminal. |
| Pairing a phone or a tablet: `client.pair_device` | missing | There is no QR code, for the address or for the app, and no list of paired devices. |
| Tailscale: serving over it, the hostname, access, tags, the control server and signing in | missing | The `rex` command turns serving on for a server on Linux. rex-blood doesn't tell when Tailscale wants a sign-in or an approval, or when it fails. The host only shows as not connected. |
| Other clients of a server, and its Tailscale (`client_joined`, `client_left`, `client_changed`, `client_connected`, `client_disconnected`, `client_connection_changed`, `creator_changed`, `tailscale_status_changed`) | missing | Nothing shows them. |
| Installing Rex for agents: `client.agents.setup` | missing | The command `rex skill setup` does it. |
| Letting agents name sessions | missing | There is no setting for it. A name that an agent gives a session is shown. |
| First steps: `client.onboarding` and the guide to a new server | missing | |
| Developer mode, with the address of the local API and the web pages that may use it | missing | |
| Superlogical Networking, and reaching other hosts through a server's Tailscale | missing | With Tailscale on this computer, hosts of the tailnet work over plain HTTP. |
| Status and version of a server | partial | The Hosts page shows whether it is online, its version and API revision, and since when it runs, in UTC. It says when a server is too old or away, but not whether rex-blood can use all of it, nor which changes are pending. |

Tests: [panels/settings_pages](../rex/panels/settings_pages_tests.blood)

Doesn't apply:

- running the server, which is a service of its own. rex-blood connects to it and says when it is away.
- the Rex Microphone, which needs an audio driver of the Mac app.

## Only in rex-blood

- `rex-blood attach` shows one terminal of a session inside another terminal.
- `rex-blood import-rune` makes a config from the settings and shortcuts of Rex Rune.
- `~/.config/rex-blood/init.lua` can take the place of `config.toml`. It has the functions of Rex's own `init.lua`.
- `terminal.images = false` keeps the room for pictures empty.
- This computer's Rex shortcuts and actions also work in sessions on other hosts. `client.local_rex_config = false`
  turns that off.

Tests: [app/config/lua_calls](../rex/app/config/lua_calls_tests.blood),
[app/config/lua_example](../rex/app/config/lua_example_tests.blood),
[app/config/rune_import](../rex/app/config/rune_import_tests.blood), [attach/attach](../rex/attach/attach_tests.blood),
[client/combined_keymaps](../rex/client/combined_keymaps_tests.blood), [screen/images](../rex/screen/images_tests.blood)
