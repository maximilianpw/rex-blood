# Compared with the official client

What the official Rex client for the Mac does, by its documentation for Rex 1.0.1, and how far rex-blood does it. The last two sections are about features of its own. The README has a [short version](../README.md#compared-with-the-official-client).

Of 380 entries 210 are done, 67 are partial, 81 are missing and 22 have no meaning on Linux or for this client.

The evidence for an entry is one or more tests that cover it, by their names. Run them with `blood test`, as [development.md](development.md) describes. "Looked at" means that it was tried in the window and has no test of its own.

## Connections

| Feature | State | Evidence | Remarks |
|---|---|---|---|
| Unix socket on this computer | done | [the user's own server](../rex/wire/endpoint_tests.blood) | Your own server is there by itself. Add another one as a host with the path of its socket. |
| Plain HTTP, tailnet address, another VPN | done | [an address that doesn't answer makes way for the next, and a name is looked up once at a time](../rex/link/worker_tests.blood) | Add the server as a host with its http address and port. |
| Several servers at once | done | [every host connects at once, asking for the session shown there last](../rex/client/shown_tests.blood) |  |
| Add, remove and reconnect hosts in the app | done | [a host is added by address, then name](../rex/panels/questions_tests.blood) | Hosts added in the app can also be renamed, given another address and moved. Those of config.toml are changed there. |
| Reconnecting | done | [a dropped terminal socket goes on where it stopped](../rex/link/machine_tests.blood) |  |
| Input that fails is never sent later | done | [input for a pane that isn't live is answered without being sent](../rex/link/machine_tests.blood) | Only what you type for a pane that is still opening waits, for at most ten seconds. |
| Port forwarding for localhost links and rex forward | done | [a link to another computer's own port opens here once the port is forwarded](../rex/app/forwarding_tests.blood) | A localhost link in a remote terminal opens through a forwarded port; Forward Port… does it by hand. rex forward works on its own. |
| Choosing the server to start with (rex -S, REX_SERVER) | done | Looked at with an address, a socket file and the name of a host | rex-blood --server takes an address or the name of a host in the config; REX_SERVER works too. |
| A bare host name as address | partial | [spellings of one endpoint share one text](../rex/wire/endpoint_tests.blood) | A name or an IPv4 address alone means HTTP on port 7297. HTTPS isn't tried first, which is left out on purpose, and an IPv6 address needs http://, brackets and a port. |
| SSH hosts (ssh://[user@]host[:port][/socket]) | missing |  | Left out on purpose. Forward the server's socket with ssh -L and add that socket as a host. |
| HTTPS hosts (built-in Tailscale, Tailscale Serve) | missing |  | Left out on purpose, because the TLS of this version of Blood is unaudited. A tailnet address over plain HTTP works. |
| Account for a login server (https://root@host) | missing |  | An address with an account in it is refused. |
| Running and managing the server | not applicable |  | The Rex server is a service of its own. rex-blood only connects to it and says when it is away. |

## Settings: Remote hosts

| Feature | State | Evidence | Remarks |
|---|---|---|---|
| Remote control per host: hosts[].remote_control | done | [the config lets another host's programs in, one host at a time](../rex/client/actions_tests.blood) | Off by default. A host added in the app has a switch on the Hosts page; one of the config file has remote_control = true there. A host that only the Rex server lists has to be added first. |
| Remote hosts: [[hosts]] (name, address) | partial | [a host that was added in the app is renamed, readdressed and moved from its menu](../rex/panels/menus_tests.blood)<br>[the hosts page says how each one is, and leads to adding, retrying and removing](../rex/panels/settings_tests.blood) | Add, rename, reorder, retry and remove hosts there; the palette disconnects them and forwards their ports. Of SSH and HTTPS addresses it only says that they aren't supported. |
| Use on iOS and iPadOS | missing |  |  |
| Set up a new server | missing |  |  |
| SSH agent | missing |  | SSH hosts are left out on purpose. |
| SSH agent socket | missing |  | SSH hosts are left out on purpose. |
| SSH agent status | missing |  | SSH hosts are left out on purpose. |

## Settings: Server

| Feature | State | Evidence | Remarks |
|---|---|---|---|
| Server status | done | [the hosts page says how each one is, and leads to adding, retrying and removing](../rex/panels/settings_tests.blood) | The Hosts page shows whether it is online, its version and API revision, and since when it runs, in UTC. |
| Compatibility | partial | [the hosts page says how each one is, and leads to adding, retrying and removing](../rex/panels/settings_tests.blood) | Says when a server is too old or away; shows no pending changes and can't update or restart a server. |
| Installed (server version) | partial | [the hosts page says how each one is, and leads to adding, retrying and removing](../rex/panels/settings_tests.blood) | The Hosts page shows each server's version, but not whether rex-blood can use all of it. |
| Remote Address | missing |  |  |
| Paired Devices | missing |  |  |
| Serve over Tailscale | missing |  | The Rex command line turns this on for a server on Linux. |
| Preferred Hostname | missing |  |  |
| Limit access to your Tailscale account | missing |  |  |
| Tags | missing |  |  |
| Control Server | missing |  |  |
| Sign in to Tailscale | missing |  |  |

## Actions: Host

| Feature | State | Evidence | Remarks |
|---|---|---|---|
| Switch host<br>`client.host.switch` | done | [switching to a host shows its session, starts one or tries again](../rex/panels/switcher_tests.blood) |  |
| Connect host<br>`client.host.connect` | done | [a host that the person disconnects is left alone until they connect it again](../rex/client/choosing_tests.blood) | Called Reconnect Host; it takes a host's name or address. Without one the palette lists the hosts, and a shortcut tries all that aren't connected, except those you disconnected. |
| Disconnect host<br>`client.host.disconnect` | done | [a host that was disconnected stays so in the next window, until the person connects it](../rex/client/kept_tests.blood) | What runs there goes on, and the host stays disconnected in the next window until you connect it. |
| Port forwarding<br>`client.host.forward_port`, `client.host.close_port_forward` | done | [a port is forwarded once, and the window says where it is](../rex/client/forwards_tests.blood) | Forward Port lists what the host's terminals listen on, or takes a number, and this computer reaches it at 127.0.0.1 until the window closes. |
| Add host<br>`client.host.add` | partial | [a host is added by address, then name](../rex/panels/questions_tests.blood) | Takes http:// addresses and Unix sockets; HTTPS and SSH were left out on purpose. |
| Remove host<br>`client.host.remove` | partial | [only hosts that were added here can be removed, after a question](../rex/panels/switcher_tests.blood) | Removes hosts added in the app, not those of the config file or the Rex server's list. |

## Session restore

| Feature | State | Evidence | Remarks |
|---|---|---|---|
| Sessions are there again after the app restarts, with their history | done | [every host connects at once, asking for the session shown there last](../rex/client/shown_tests.blood) |  |
| Sessions, tabs and panes return after the server restarts | done | [another server in the place of the old one has every pane restored before it takes input](../rex/link/lost_tests.blood) |  |
| The window is as it was left | partial | [a window opens with the bar, the filter and the folded hosts of the last one](../rex/app/app_tests.blood) | Size, sidebar, bar, the activity view and its order, and folded and disconnected hosts come back. Only the font zoom starts over. |
| Programs that resume (OSC 7577, resume rules) | not applicable |  | The server does this alone, whichever client is connected. |

## Sidebar

| Feature | State | Evidence | Remarks |
|---|---|---|---|
| Hosts, sessions and tabs | done | [every session lists its tabs, and one that is folded says how many it has, also after a restart](../rex/app/sidebar_tests.blood) | Every session lists its tabs and can be folded, and so can hosts. A folded session shows how many tabs it has, and the most urgent status among them. |
| Find a session from the sidebar | done | [the filter has the keyboard, narrows as it is typed into and goes to what is chosen](../rex/app/sidebar_tests.blood) | The search button or Alt+Shift+F filters the sidebar by the names of tabs, sessions and hosts; Enter goes to the chosen row. |
| Width by dragging, reset and closing by dragging | done | [the sidebar's edge makes it wider, puts it back and closes it](../rex/chrome/view_tests.blood) |  |
| Drag sessions and hosts into another order | done | [a dragged session goes among those of its host, and a dragged host keeps its place for the next start](../rex/app/sidebar_tests.blood) | The server keeps the order of its sessions, and rex-blood remembers that of the hosts; an order that another client sets is followed. |
| Icon of a host from init.lua (icon of rex.host) | missing |  | Every host has the same icon, in a colour of its own. |

## Actions: Session

| Feature | State | Evidence | Remarks |
|---|---|---|---|
| New, change, next, previous and refresh<br>`session.new`, `session.switch`, `session.next`, `session.previous`, `session.refresh` | done | [sessions are gone through across hosts](../rex/client/commands_tests.blood)<br>[a new session goes to the host that the person chooses, and without a question when there is one](../rex/client/choosing_tests.blood) | Alt+N, Alt+K and Alt+R. |
| Go to session<br>`session.select` | done | [sessions are gone through across hosts](../rex/client/commands_tests.blood) |  |
| Rename, close and undo close<br>`session.rename`, `session.close`, `session.undo_close` | done | [what was closed comes back where it was](../rex/client/commands_tests.blood)<br>[renaming starts with the name selected, and typing replaces it](../rex/panels/questions_tests.blood) | Alt+Shift+T brings back what this window closed, for one minute or as long as closing.undo says, at most ten. |
| New session on host<br>`session.new.on_host` | done | [a new session goes to the host that the person chooses, and without a question when there is one](../rex/client/choosing_tests.blood) | Ctrl+Alt+N. |
| Fold sessions in the sidebar<br>`session.collapse`, `session.expand`, `session.collapse_others` | done | [every session lists its tabs, and one that is folded says how many it has, also after a restart](../rex/app/sidebar_tests.blood) | Click the arrow beside a session, or use its menu or the palette, while tabs are in the sidebar; what is folded is remembered. |

## Tabs

| Feature | State | Evidence | Remarks |
|---|---|---|---|
| Tab bar (shrinking, overflow, wheel, close button, middle click, rename, menu) | done | [the close button of a tab in the background closes that tab and shows no other](../rex/app/commands_tests.blood)<br>[a second click renames, and the close button shows under the pointer](../rex/chrome/view_tests.blood)<br>[a tab's menu](../rex/panels/menus_tests.blood) | The wheel steps through tabs that don't all fit. |
| Drag tabs into another order | done | [a dragged tab lands in front of the one it is dropped on](../rex/chrome/view_tests.blood) |  |
| Drag a tab to another session | done | [a tab that is let go on a session goes there, and is on show](../rex/app/activity_tests.blood) | Drop the tab on another session of the same host in the sidebar. |
| Tab and pane names | done | [a tab is called what the person called it, or else what runs in it](../rex/client/shown_tests.blood) |  |
| Program icons on tabs and panes | partial | [a tab gets the icon of the program that tells its status before those that run](../rex/app/activity_tests.blood) | Programs of a kind share an icon: all agents look alike, and unknown programs get the terminal's. |

## Actions: Tab

| Feature | State | Evidence | Remarks |
|---|---|---|---|
| New, close, rename, next, previous<br>`client.tab.new`, `client.tab.close`, `client.tab.rename`, `client.tab.next`, `client.tab.previous` | done | [tabs are gone through in order and round the ends](../rex/client/commands_tests.blood)<br>[a tab is closed from its command and from its own button](../rex/client/commands_tests.blood)<br>[a tab's menu](../rex/panels/menus_tests.blood)<br>[a new tab is asked for in the row of the session on show, or in the bar when there is none](../rex/chrome/view_tests.blood) | Alt+T, Ctrl+Alt+W, Ctrl+Tab and Ctrl+Shift+Tab. |
| Go to tab<br>`client.tab.goto` | done | [tabs are gone through in order and round the ends](../rex/client/commands_tests.blood) | Alt+1 to Alt+9; Alt+9 is the last tab. |
| Move tab<br>`client.tab.move`, `client.tab.move.backward`, `client.tab.move.forward`, `client.tab.move_to_previous_session`, `client.tab.move_to_next_session` | done | [tabs are moved one step, round the ends, and to where they are dropped](../rex/client/commands_tests.blood) |  |
| Close other tabs<br>`client.tab.close_others` | done | [the other tabs and the other panes close after one question, and come back one by one](../rex/client/closing_tests.blood) |  |
| Mute tab<br>`client.tab.mute` | done | [a muted tab doesn't notify, isn't gone to and looks quiet until it is unmuted](../rex/client/attention_tests.blood) | Run Mute Tab from the palette; the tab stays muted until you unmute it, also in the next window. |
| Mark as unread<br>`client.tab.unread` | done | [a tab can be marked as unread, also the one on show, and then it is gone to again](../rex/client/attention_tests.blood) | Ctrl+Alt+U. |
| Move tab to new window<br>`client.tab.move_to_new_window` | missing |  | A second window can be opened with Alt+Shift+N, but no action sends a tab there. |

## Settings: Toolbar and tabs

| Feature | State | Evidence | Remarks |
|---|---|---|---|
| Use color for tab icons: tabs.icon_color | done | [icons have a colour everywhere, in the tab on show, only for its focused pane or not at all](../rex/chrome/view_tests.blood) |  |
| Closing last tab | done | [the last tab and the last pane take their session with them when the config says so](../rex/client/closing_tests.blood) | tabs.closing_last; the session stays by default. |
| Toolbar layout: tabs.position | partial | [tabs on top do what tabs in the sidebar do](../rex/chrome/view_tests.blood) | tabs.position puts tabs in a sidebar on the left or on top, not below or on the right. |
| Toolbar behavior | partial | [the bar, the filter and folded hosts are kept for the next start](../rex/app/commands_tests.blood) | A command hides or shows the bar and remembers it; it can't show on hover. |
| Show tab icons: tabs.icon_count | partial | [a tab shows as many of its icons as leave room for its name](../rex/chrome/activity_tests.blood) | tabs.icon_count, up to five on top and three in the sidebar; panes whose programs share an icon show it once, not one each. |
| Tabs fill available space | partial | [tabs that fill the bar share it from two on, and shrink as before](../rex/chrome/geometry_tests.blood) | tabs.fill_width makes two or more tabs on top share the whole bar; a tab alone keeps its background, which the official client leaves out. |
| Shell icon theme | missing |  |  |

## Panes

| Feature | State | Evidence | Remarks |
|---|---|---|---|
| Zoom | done | [a pane fills the tab and goes back, and another in focus ends that](../rex/client/commands_tests.blood) | Alt+Shift+Enter. |
| Pane headers | done | [a split has headers, a pane alone has none, and a floating one always has](../rex/look/metrics_tests.blood) | Shown on every pane of a split and on floating ones; hover, always and hidden are settings. |
| Click a pane's header to focus the pane | done | [a press on a header focuses its pane, and the right button opens the pane's menu](../rex/app/pointer_tests.blood) |  |
| Right-click a pane's header | done | [a press on a header focuses its pane, and the right button opens the pane's menu](../rex/app/pointer_tests.blood) |  |
| Drag a pane by its header to swap, dock or move it to a tab | done | [a pane dropped at the edge of another asks once for a split there, and the layout waits for the server](../rex/app/carry_tests.blood)<br>[a pane dropped on a tab in the sidebar moves there](../rex/app/carry_tests.blood)<br>[a carried pane goes to another tab of the session on show, and that tab says so](../rex/chrome/carry_tests.blood) | Drop it near an edge of another pane to split that one, in its middle to change places, or on another tab of the session. Escape or the right button leaves it where it was. A floating pane's header moves the pane itself. |
| Floating panes: open, float, put back, bring forward, minimize, restore | done | [a new floating pane is in front, and can be moved, sized and put away](../rex/client/commands_tests.blood) |  |
| Move and resize a floating pane with the pointer | done | [a floating pane is sized at its edges and corners](../rex/app/pointer_tests.blood) | Drag the header to move it, any edge or corner to size it. |
| Outline, fading of other panes, focus follows the mouse | done | [the pointer passing over a pane turns to it but takes it from nobody](../rex/client/input_tests.blood)<br>[only the focused pane's outline draws the eye](../rex/look/palette_tests.blood)<br>[the focused pane has an outline when the setting says so, whatever the density](../rex/app/panes_tests.blood) | Fading is on at first; the outline and focus that follows the pointer are off until you turn them on in Settings. |
| Which client decides a pane's size | done | [a pane that another client takes is left to it](../rex/client/panes_tests.blood) |  |
| A sign that another client sizes the pane | done | [a pane that another client sizes has a sign until this one sizes it](../rex/app/panes_tests.blood) | A small sign in the pane's lower right corner says so; click it to size the pane here. |
| Blocks that aren't terminals | done | [a block that isn't a terminal has a pane but no stream](../rex/client/panes_tests.blood) |  |

## Splits

| Feature | State | Evidence | Remarks |
|---|---|---|---|
| Splits laid out by the server | done | [panes share edges, leave the gap between them and end at the tab's edges](../rex/model/layout_tests.blood) |  |
| Drag dividers | done | [dragging the line between two panes changes their share](../rex/app/app_tests.blood) |  |
| Double-click a divider to make both sides equal | done | [a double click on the line between two panes makes them equal](../rex/app/pointer_tests.blood) |  |
| Autobalance splits | done | [a tab stays even when panes come and go, unless a divider was moved](../rex/client/panes_tests.blood) |  |

## Actions: Pane

| Feature | State | Evidence | Remarks |
|---|---|---|---|
| Split<br>`pane.split`, `pane.split.left`, `pane.split.right`, `pane.split.up`, … | done | [a pane is split on each side](../rex/client/commands_tests.blood) | Alt+Shift with the arrows, Alt+D, Alt+Shift+D and Alt+Enter split. |
| Focus<br>`pane.focus`, `pane.focus.left`, `pane.focus.right`, `pane.focus.up`, … | done | [the focus moves to the pane on that side](../rex/client/commands_tests.blood) | Ctrl+Alt with the arrows, Alt+] and Alt+[ move the focus. |
| Move pane<br>`pane.move`, `pane.move.left`, `pane.move.right`, `pane.move.up`, `pane.move.down` | done | [panes change places](../rex/client/commands_tests.blood) | Ctrl+Alt+Shift with the arrows; the pane changes places with its neighbour. |
| Floating panes<br>`pane.float`, `pane.new_floating`, `pane.minimize_floating` | done | [minimising with no floating pane in sight brings back the one that was put away last](../rex/client/commands_tests.blood) | Ctrl+Alt+Enter floats a pane; Ctrl+Alt+M minimises it, or brings back the last one when none is on show. |
| Minimise all floating panes<br>`pane.minimize_all_floating` | done | [all floating panes are put away at once, and come back](../rex/client/commands_tests.blood) | Ctrl+Alt+Shift+Enter. |
| Zoom, resize, balance<br>`pane.zoom`, `pane.resize`, `pane.balance` | done | [borders move by keys and by the pointer, and all come back to the middle](../rex/client/commands_tests.blood) | Alt+Shift+Enter zooms. |
| Close, rename, move to a tab<br>`pane.close`, `pane.rename`, `pane.move_to_new_tab`, `pane.move_to_tab` | done | [a pane gets a tab of its own](../rex/client/commands_tests.blood)<br>[a pane is closed, and the last one takes its tab with it](../rex/client/commands_tests.blood)<br>[a pane's menu, its new name and closing it are about the pane](../rex/panels/panels_tests.blood) | Move Pane to Tab lists the tabs of the same session. |
| Close other panes<br>`pane.close_others` | done | [the other tabs and the other panes close after one question, and come back one by one](../rex/client/closing_tests.blood) |  |
| Insert path<br>`pane.insert_path` | done | [a path is inserted for a file or for the folder that is open](../rex/panels/folders_tests.blood) | Ctrl+Alt+I. |
| Go to anything<br>`pane.go_to` | done | [every word typed has to fit the pane, its program, its folder or where it is](../rex/panels/anywhere_tests.blood) | Alt+P. |
| Insert file<br>`pane.insert_file` | done | [files go up one after another as one batch](../rex/app/transfers_tests.blood) | The files you choose, at most 16 at once, are sent to the pane's host, which types their paths. |
| Copy block ID<br>`pane.copy_id` | done | [what a person copies about the window is on the clipboard, and what others may see has no names](../rex/app/commands_tests.blood) | Called Copy Pane ID. |
| Copy, paste, select all<br>`pane.copy`, `pane.paste`, `pane.select_all` | done | [pasting reads the clipboard first and then writes to the focused terminal](../rex/app/app_tests.blood)<br>[everything can be selected and copied](../rex/screen/scrolling_tests.blood) | Alt+C, Alt+V and Alt+A, or Ctrl+Shift+C and Ctrl+Shift+V. |
| Prompts and scrolling<br>`client.prompt.previous`, `client.prompt.next`, `client.scroll.page_up`, `client.scroll.page_down`, … | done | [scrolling goes by lines, pages and to the ends](../rex/screen/scrolling_tests.blood)<br>[prompts are jumped to from the top of the screen](../rex/screen/scrolling_tests.blood) | Alt with Up and Down goes from prompt to prompt; Alt or Shift with PageUp and PageDown, and Alt with Home and End, scroll. |
| Enter and exit copy mode<br>`pane.copy_mode.enter`, `pane.copy_mode.exit` | done | [copy mode selects, copies and gives the terminal back](../rex/screen/copying_tests.blood) | Alt+Shift+C enters; Escape and q leave. |
| Keys of copy mode that are also shortcuts | done | [the keys of copy mode are its own, before any shortcut](../rex/app/input_tests.blood) | While copy mode is on, its keys, such as Ctrl+D and Ctrl+F, come before shortcuts with the same keys. |
| Go to directory<br>`pane.go_to_directory` | partial | [a shell clears its line before cd is typed and entered](../rex/client/directories_tests.blood) | Changes the folder of the shell in the pane, but can't open one in a new tab. |
| View activity<br>`pane.view_activity` | partial | [the activity view groups what programs do by what is most pressing, the latest first](../rex/app/activity_tests.blood) | There is no such action; the sidebar's activity view (Alt+.) and Go to Anything list the same programs. |
| Copy mode as actions<br>`pane.copy_mode.move`, `pane.copy_mode.select`, `pane.copy_mode.swap_ends`, `pane.copy_mode.yank`, … | partial | [the keys of copy mode are its own, before any shortcut](../rex/app/input_tests.blood) | All the Mac's copy mode keys work, but they can't be changed or run as actions. |
| Insert photo and Quick Look<br>`pane.insert_photo`, `client.quick_look` | not applicable |  | Apple's photo library and Quick Look exist only on the Mac. |

## Settings: Panes

| Feature | State | Evidence | Remarks |
|---|---|---|---|
| Pane style: panes.density | done | [compact panes touch and comfortable ones are cards](../rex/look/metrics_tests.blood) | panes.density; the default is compact. |
| Pane header behavior: panes.headers | done | [headers on hover leave the terminals their whole panes, and floating ones keep theirs](../rex/app/pointer_tests.blood) | panes.headers, with one more value: auto, the default, leaves the header out when a pane is alone. |
| Confirm before closing: closing.confirm | done | [a program that says it is idle is closed without a question, unlike one that works or says nothing](../rex/client/closing_tests.blood) | closing.confirm; if_program asks while a program works, waits or has just finished, and also about programs that report no status, such as vim. |
| Time limit: closing.undo | done | [a server that can be told how long keeps what was closed that long, and an old one for a minute](../rex/client/closing_tests.blood) | closing.undo, off or up to ten minutes; Rex servers older than 1.0.2 keep what was closed for a minute at most. |
| Padding X: panes.padding | done | [the grid leaves room for the padding](../rex/client/panes_tests.blood) | panes.padding, 0 to 32 pixels; the default is 8. |
| Highlight active pane edges: panes.highlight_active | done | [the focused pane has an outline when the setting says so, whatever the density](../rex/app/panes_tests.blood) | panes.highlight_active, off by default, outlines the focused pane when a tab shows several; a focused floating pane has the outline either way. |
| Highlight color | done | [the outline has the accent, or the colour of the terminal's theme that the setting names](../rex/app/panes_tests.blood) |  |
| Content opacity: panes.fade_inactive, panes.fade_inactive_headers | done | [the other panes fade as the theme or the setting says, unless that is turned off](../rex/app/panes_tests.blood) |  |
| Autobalance splits | done | [a tab stays even when panes come and go, unless a divider was moved](../rex/client/panes_tests.blood) | panes.autobalance, on by default. |
| Focus follows mouse: panes.focus_follows_mouse | done | [the pointer passing over a pane turns to it but takes it from nobody](../rex/client/input_tests.blood) | panes.focus_follows_mouse. |
| Preserve width when resizing sidebar | partial | Looked at | The window always keeps its width and the panes resize; the other way can't be chosen. |
| Padding Y: panes.padding_vertical | partial | [the grid leaves room for the padding](../rex/client/panes_tests.blood) | panes.padding_vertical also applies above the text when the pane has a header. |
| Fill with program colors | partial | [a full-screen program's colours go on into the padding, each from its nearest cell](../rex/screen/padding_tests.blood) | panes.fill_padding is on, like the Mac's Automatic, or off; there is no Always. |
| Vim motions in list search fields | partial | [keys move through the rows that can be chosen, and around the ends](../rex/panels/palette_tests.blood) | Ctrl+J and Ctrl+K always move the highlight; this can't be turned off. |
| Sidebar text size | missing |  | The sidebar's text has a fixed size. |
| Use a gesture to toggle the sidebar | missing |  | Touchpad gestures aren't read. |
| Include pane header | missing |  | Headers always have the theme's colour. |
| Highlight opacity | missing |  |  |
| Animate active pane highlight | missing |  | The outline switches at once. |
| Surface opacity | missing |  |  |
| Minimized floating windows (corner) | missing |  | Minimized panes are always at the bottom right. |
| Use trackpad gestures | missing |  | Touchpad gestures aren't read. |
| Animation style | missing |  | Panes and the sidebar move at once, without animation. |

## Closing

| Feature | State | Evidence | Remarks |
|---|---|---|---|
| Question before closing | done | [the question names what closes, what stops and how long it can be brought back](../rex/client/closing_tests.blood) |  |
| Undo closing | done | [what was closed can be brought back from the message that says so](../rex/app/notices_tests.blood) | The message about what closed has an Undo button for six seconds; Alt+Shift+T works for as long as closing.undo says. |
| Closing the window leaves everything running | done | [closing the window gives the terminals back and leaves everything running](../rex/app/app_tests.blood) |  |

## Menus and dialogs

| Feature | State | Evidence | Remarks |
|---|---|---|---|
| Context menus for hosts, sessions, tabs, panes and the sidebar | done | [a tab's menu](../rex/panels/menus_tests.blood)<br>[a session's menu, on a host that is online and one that isn't](../rex/panels/menus_tests.blood)<br>[a host's menu offers what helps it, and asks before it removes it](../rex/panels/menus_tests.blood)<br>[a pane's menu, its new name and closing it are about the pane](../rex/panels/panels_tests.blood)<br>[the sidebar's menu names what the switch does next](../rex/panels/menus_tests.blood) |  |
| Open Link and Copy Link in a pane's menu | done | [the menu of a pane opens and copies the link it was opened on](../rex/app/input_tests.blood)<br>[a pane's menu has its link first, and copies only a selection](../rex/panels/menus_tests.blood) | For links with an address; the menu of a plain path of a file has no such rows. |

## Terminal

| Feature | State | Evidence | Remarks |
|---|---|---|---|
| Selection with the mouse | done | [a drag selects characters, and a click takes the selection away](../rex/screen/pointer_tests.blood) | Alt and drag selects a block, and Shift and click extends the selection. |
| Links (OSC 8 and plain addresses) | done | [the link under the pointer says where it leads, below the text or else above it](../rex/screen/links_tests.blood) | Ctrl+click opens a link; while Ctrl is held, a line in the terminal shows where it leads. |
| Links to files | done | [a link to a file means the computer that its terminal runs on](../rex/app/transfers_tests.blood) | Files on this computer open after a question; those on other hosts are downloaded first. A setting changes the question. |
| Programs write to the clipboard (OSC 52, clipboard_written) | done | [what a program copies reaches the clipboard only from the pane someone works in](../rex/client/status_tests.blood) | Only the focused pane may, and a setting allows it, asks first or refuses. |
| Paste text | done | [pasting reads the clipboard first and then writes to the focused terminal](../rex/app/app_tests.blood) |  |
| Mouse for programs | done | [a program that follows the mouse hears what it asked for, once a cell](../rex/screen/pointer_tests.blood) | Shift keeps the mouse for selecting text. |
| Search | done | [the search starts at the newest match and steps back from there](../rex/screen/search_tests.blood) | Alt+F or Ctrl+Shift+F opens it; the rest of the terminal isn't dimmed. |
| Copy mode | done | [v, V and Ctrl+V select, and the same key again stops](../rex/screen/copy_mode_tests.blood)<br>[copy mode selects, copies and gives the terminal back](../rex/screen/copying_tests.blood) | Alt+Shift+C enters it, and the keys are those of vi. |
| Input methods | done | [what an input method puts together shows in the find bar, and goes when the window loses the keyboard](../rex/app/pointer_tests.blood)<br>[what an input method puts together shows in an open panel and goes when it is done](../rex/app/pointer_tests.blood)<br>[an input method composes in the bar while it is open](../rex/screen/search_tests.blood)<br>[what an input method composes shows at the cursor, and nothing ends it](../rex/screen/screen_tests.blood) | Text being composed shows in the terminal, in Find, in panels and in the sidebar's filter. |
| Titles, directory and jumping between prompts | done | [prompts are jumped to from the top of the screen](../rex/screen/scrolling_tests.blood) | Alt+Up and Alt+Down jump between prompts. |
| Colour queries and the terminal's theme | done | [the panes on screen are taken, then sized, then coloured](../rex/client/panes_tests.blood) |  |
| Cursor shape and blinking | done | [the settings pick the cursor until the program does](../rex/screen/screen_tests.blood) |  |
| terminal.url_clicked | partial | [a link that was clicked opens for the pane someone works in](../rex/client/status_tests.blood) | Links that the server reports as clicked open, but a click in rex-blood itself never reaches Lua hooks. |
| Images (Kitty graphics and sixel) | partial | [a picture comes back at its cell with its size, layer, offsets, source and IDs](../rex/native/pictures_tests.blood)<br>[pictures and sixel data leave the cursor and the text where the server has them](../rex/native/agreement_tests.blood)<br>[however many pictures a program shows, a terminal takes no more slots of the window than its part](../rex/screen/images_tests.blood) | Kitty graphics, still and animated. Sixel pictures aren't drawn, as in the server's own library. |
| Paste an image, drop files, upload to a remote host | partial | [a terminal on this computer gets the paths of the files themselves, however many](../rex/app/transfers_tests.blood)<br>[files go up one after another as one batch](../rex/app/transfers_tests.blood)<br>[the pane under something dragged is outlined and gets what is let go there](../rex/app/transfers_tests.blood) | A terminal on this computer gets the paths of the files themselves, folders too. For another host files and images are uploaded first; folders are refused. |
| Download files, list of transfers | partial | [a file from another computer is fetched into the folder for downloads and then opened](../rex/app/transfers_tests.blood) | Clicking a link to a file on another host downloads and opens it, with progress and Cancel; no command downloads a file by its path. |
| Scrolling through the history | partial | [the thumb is wide while the pointer is near, and dragging it goes anywhere in the history](../rex/screen/thumb_tests.blood) | The scrollbar can be dragged and clicked, but the text moves by whole lines, not by pixels. |
| terminal.selection_copied | missing |  | Selecting text here isn't reported to the server, so Lua hooks don't hear of it. |

## Actions: Find

| Feature | State | Evidence | Remarks |
|---|---|---|---|
| Find<br>`client.find.open`, `client.find.next`, `client.find.previous` | done | [shortcuts for searching count while Find is open](../rex/client/keymaps_tests.blood) | Alt+F or Ctrl+Shift+F opens it; Alt+G and Alt+Shift+G step while it is open. |

## Settings: Terminal

| Feature | State | Evidence | Remarks |
|---|---|---|---|
| Show key sequence hints | done | [what can follow shows after the first key of a sequence and in a mode, unless the config says no](../rex/app/hints_tests.blood) | The setting is `shortcuts.show_hints`. When it is off, a key mode still shows its name. |
| Copy on selection: clipboard.copy_on_select | done | [copy on select fills both clipboards](../rex/screen/pointer_tests.blood) | The setting is `clipboard.copy_on_select`. The middle mouse button pastes selected text, whether it is on or off. |
| Clipboard read access: clipboard.read | done | [the program that the person works with reads the clipboard when that is allowed](../rex/app/clipboard_tests.blood) | The setting is `clipboard.read`: ask, allow or deny. Only the program in the focused pane can read the clipboard. |
| Links that open apps: terminal.links_open_apps | done | [web links open at once, other programs are asked about and nonsense isn't opened](../rex/app/app_tests.blood) | The setting is `terminal.links_open_apps`. Mail links open without a question, like web links. |
| Show recently used paths (Insert Path) | done | [the paths used last on the host come first, until another folder is opened](../rex/panels/folders_tests.blood)<br>[an inserted path is kept with its host, and all are forgotten when the setting goes off](../rex/app/commands_tests.blood) |  |
| Prefer generated titles | done | [a title that the shell set gives way to the program and its folder, when the config wants that](../rex/client/status_tests.blood) | The setting is `tabs.prefer_generated_titles`. |
| Startup command | done | [every new terminal on this computer runs the startup command, and none elsewhere or in between](../rex/client/commands_tests.blood) |  |
| Selection foreground | partial | [every theme survives being written as a Ghostty theme](../rex/look/theme_file_tests.blood) | There is no setting for it, but `selection-foreground` in a theme file of your own sets the colour of selected text. |
| Selection background | partial | [a Ghostty theme file gives a whole theme](../rex/look/theme_file_tests.blood) | There is no setting for it, but `selection-background` in a theme file of your own sets the fill of a selection. |
| Default folder: tabs.new_tab_directory | partial | [new terminals start in the folder that the config names](../rex/client/commands_tests.blood) | `tabs.new_tab_directory` takes a folder, for new tabs and panes too. One with `~` is ignored on another host until a terminal there has told where home is. |
| Previews of the font, the cursor and the selection in the settings | partial | Looked at | The settings show no sample, but each change shows at once in the terminals behind them. |
| Smooth scrolling | missing |  | The history always scrolls by whole lines, which is also what the Mac app does by default. |
| Smooth terminal resizing | missing |  | Text keeps its old width until the server has answered, so it lags behind while you drag. |
| Play animation on copy | missing |  | Nothing on the screen confirms a copy. |
| Rounded corners (selection) | missing |  | Selections always have square corners. |
| Trusted links | missing |  | The question offers only Open and Cancel, so there is no list of trusted links. |
| Option key | not applicable |  | Alt always sends Alt here, and AltGr types the characters of the keyboard layout. |

## Settings: Terminal colours

| Feature | State | Evidence | Remarks |
|---|---|---|---|
| Improve text contrast | done | [text that can hardly be read moves away from its background, unless that is turned off](../rex/screen/view_tests.blood) | The setting is `appearance.improve_contrast`. |
| Bold text uses bright colors: terminal.bold_is_bright | partial | [bold text in one of the first eight colours is bright when that is asked for](../rex/screen/view_tests.blood) | `terminal.bold_is_bright` turns it on or off for every theme; it can't be limited to light or to dark themes. |
| Use Display P3 color space | missing |  | Colours are always read as sRGB, which is also the Mac app's default. |
| Force theme palette for text | missing |  | Programs always get exactly the RGB and extended colours that they ask for. |

## Settings: Terminal font

| Feature | State | Evidence | Remarks |
|---|---|---|---|
| Terminal font: font.family | done | [the installed fonts are listed, and any other can be typed](../rex/panels/settings_tests.blood) | The setting is `font.family`. The settings page lists the installed fonts, monospaced ones first, and you can also type a name. |
| Font size: font.size | done | [another font keeps the grid](../rex/screen/screen_tests.blood) | The setting is `font.size`. A point is 1/72 inch, so the same number looks larger than on a Mac. |
| Font weight: font.weight | done | [a weight that the window can't draw becomes the nearest one it can](../rex/app/fonts_tests.blood) | The setting is `font.weight`. Text is drawn in weights from 100 to 900, and any other number becomes the nearest of those. |
| Line height: font.line_height | done | Looked at | The setting is `font.line_height`, from 0.8 to 2 times the font's own height. |
| Ligatures: font.ligatures | done | Looked at | The setting is `font.ligatures`. It is on by default, for fonts that have ligatures. |
| Fallback fonts: font.fallbacks | done | Looked at | The setting is `font.fallbacks`. Emoji come from a colour font first, whatever the list says. |
| Font style | partial | [a weight that the window can't draw becomes the nearest one it can](../rex/app/fonts_tests.blood) | `font.weight` picks faces such as Light or Medium; there is no choice by name, or of widths such as Condensed. |
| Bold face | partial | [bold text goes back to automatic, and padding to the same on every side](../rex/panels/settings_tests.blood) | `font.bold_weight` picks the weight of bold text, not a face by its name. |
| Force bold and italic styles | partial | Looked at | A font without italics is slanted automatically; one without bold gets no imitation, and there is no switch. |
| Character spacing | missing |  | Characters always have the font's own width. |
| Render bold and italic | missing |  | Bold and italic text are always drawn as such. |
| Italic face | missing |  | Italic text always uses the font's own italic, or slanted letters when it has none. |
| Bold italic face | missing |  | Bold italic text always uses the font's own face, or slanted letters when it has none. |
| Font smoothing | not applicable |  | This is macOS's own way to draw thicker text. Here the edges of text are always smooth. |

## Settings: Cursor

| Feature | State | Evidence | Remarks |
|---|---|---|---|
| Cursor style: terminal.cursor_style | done | [the settings pick the cursor until the program does](../rex/screen/screen_tests.blood) | The setting is `terminal.cursor_style`. |
| Adjust thickness | done | [the thickness is that of a bar, an underline and the outline of a block without the keyboard](../rex/screen/view_tests.blood) |  |
| Force style | done | [a shape that is forced stays, and a program still says whether it blinks](../rex/screen/screen_tests.blood) |  |
| Blink speed: terminal.cursor_blink | partial | [the cursor blinks at the rate of the settings while it has the keyboard](../rex/screen/screen_tests.blood) | `terminal.cursor_blink` has no custom speed and is off by default. Blinking stops a minute after the last key. |
| Blink interval | missing |  | Only the three fixed speeds can be chosen. |
| Rounded corners | missing |  | The cursor always has square corners. |
| Smooth movement | missing |  | The cursor always jumps from cell to cell. |
| Cursor shaders | missing |  | There are no cursor shaders. |
| Cursor shader | missing |  | There are no cursor shaders, so there is no trail to choose. |

## Status

| Feature | State | Evidence | Remarks |
|---|---|---|---|
| Blocked, failed and finished programs on tabs | done | [words of a tab, first match wins](../rex/model/status_tests.blood) | Tabs say it with a label such as Needs input, Error or Done, or with a coloured dot where there is no room. |
| In-progress spinner on tabs | done | [a spinner takes ten steps a second as long as one is in sight](../rex/chrome/activity_tests.blood) | `notifications.show_working_in_tabs` adds the word Working to the spinner. |
| Progress bars (progress of OSC 7501 and OSC 9;4) | done | [the bar shows progress unless trouble has the attention](../rex/model/status_tests.blood) | Progress is a line under the tab's name. |
| What the program says (msg and title of a report) | done | [a tip says what a program says, and which tabs need you](../rex/chrome/activity_tests.blood) | It shows in the tab's tooltip and in the activity view. |
| Status in the session picker | done | [the switcher finds tabs too, and shows what waits for the person](../rex/panels/switcher_tests.blood) |  |
| Status of a folded host | done | [a host says why it is away, also while it connects again, and what its sessions want](../rex/client/hosts_tests.blood) |  |
| Status of a minimized floating pane | done | [a floating pane that was put away still says what it wants](../rex/client/status_tests.blood) | A minimized pane shows a coloured dot or a spinner, without the label. |
| Counter of tabs that need you, and going to the next one | done | [tabs that need the person are counted and visited, blocked first](../rex/model/status_tests.blood) |  |
| Activity view<br>`client.sidebar.activity.toggle` | done | [each agent of a tab has a row of its own that goes to its pane, and those that are idle are at the end](../rex/app/activity_tests.blood) | Every program that reports its status has a row, by priority or by session; the window remembers the order you chose. |
| Mute a tab | done | [a muted tab doesn't notify, isn't gone to and looks quiet until it is unmuted](../rex/client/attention_tests.blood) | A muted tab stays muted at the next start too, for as long as the tab exists. |
| Several status records in one terminal (ids of OSC 7501) | done | [a pane folds its records, blocked over error over working over done over idle](../rex/model/status_tests.blood) | A pane shows only the most pressing of its records. |
| Text from programs is not trusted (control characters, markup, floods of notifications) | done | [names and messages are cleaned, and a title stands in for a message](../rex/model/status_tests.blood)<br>[markup in a note is shown, not obeyed](../rex/desktop/text_tests.blood)<br>[escaped text has no markup left in it and says the same](../rex/desktop/text_tests.blood)<br>[a flood of records forgets the least recently updated](../rex/model/status_tests.blood) |  |
| Status that was reported before the window opened | done | [every terminal is asked once what went on before, three at a time](../rex/client/status_tests.blood) |  |

## Notifications

| Feature | State | Evidence | Remarks |
|---|---|---|---|
| Desktop notifications for blocked, failed, finished and program messages | done | [what is announced](../rex/model/status_tests.blood) |  |
| Clicking a notification brings you to the pane | done | [a click on a notification shows the pane it was about](../rex/app/app_tests.blood) | The window comes forward only if the notification program hands over an activation token. |
| Notifications go away once the tab was seen | done | [a notification is taken back once the person looks, the program stops asking or the pane goes](../rex/client/status_tests.blood) |  |
| Bell<br>`terminal.bell` | partial | [words of a tab, first match wins](../rex/model/status_tests.blood) | A hidden tab says Bell; there is no sound or notification, and the window doesn't ask for attention. |
| Sound | missing |  | Nothing makes a sound, not even through the desktop's notifications. |

## Settings: Notifications

| Feature | State | Evidence | Remarks |
|---|---|---|---|
| Include idle processes in activity | done | [each agent of a tab has a row of its own that goes to its pane, and those that are idle are at the end](../rex/app/activity_tests.blood) | `sidebar.idle_in_activity`, on by default, lists idle programs at the end of the activity view. |
| Show system notifications: notifications.desktop | done | [without system notifications nobody is told, but tabs still say it](../rex/client/status_tests.blood) | `notifications.desktop`; it also tells about hidden tabs while the window is in front. |
| Terminal notifications: notifications.program_messages | done | [a program's own message passes on unless seen, muted, switched off or empty](../rex/model/status_tests.blood) | `notifications.program_messages`; turning off `notifications.desktop` turns these off too. |
| Show activity in tabs: notifications.show_in_tabs, notifications.show_working_in_tabs | partial | [words of a tab, first match wins](../rex/model/status_tests.blood) | What a program says shows in a tooltip and the activity view, not on the tab itself. |
| Working: notifications.working | partial | [nothing is announced when seen, muted or switched off](../rex/model/status_tests.blood) | Turns only the notification on or off; the spinner has no switch of its own and there is no sound. |
| Blocked: notifications.blocked | partial | [nothing is announced when seen, muted or switched off](../rex/model/status_tests.blood) | Turns only the notification on or off; the tab's mark has no switch of its own; no sound. |
| Error: notifications.error | partial | [nothing is announced when seen, muted or switched off](../rex/model/status_tests.blood) | Turns only the notification on or off; the tab's mark has no switch of its own; no sound. |
| Done: notifications.done | partial | [nothing is announced when seen, muted or switched off](../rex/model/status_tests.blood) | Turns only the notification on or off; the tab's mark has no switch of its own; no sound. |
| Notification position | missing |  | Messages inside the window always appear at the top right. |
| Animate blocked tabs | missing |  | A blocked tab keeps a still, coloured mark. |
| Play sounds | missing |  | rex-blood makes no sound at all. |
| Sound volume | missing |  | There are no sounds yet, so there is no volume either. |
| Tailscale sign-in | missing |  | rex-blood doesn't tell when Tailscale wants you to sign in. |
| Tailscale device approval | missing |  | rex-blood doesn't tell when a Tailscale device waits for approval. |
| Tailscale failures | missing |  | rex-blood doesn't tell when Tailscale fails; the host only shows as not connected. |
| Badge Dock icon | not applicable |  | Linux has no Dock; the window's own bar and sidebar count the tabs that need you. |

## Events

| Feature | State | Evidence | Remarks |
|---|---|---|---|
| Session events (created, destroyed, renamed, moved, view changed, windows, blocks, owner) | done | [what another client changes is on show](../rex/client/shown_tests.blood) |  |
| event_dropped | done | [after events were left out every status is read again](../rex/client/status_tests.blood) |  |
| keymap_changed | done | [a config that changes changes the shortcuts, and the same one changes nothing](../rex/client/keymaps_tests.blood) |  |
| hosts_changed (hosts from rex hosts) | done | [hosts that the local server knows come after those of the config](../rex/client/shown_tests.blood) | Hosts with only an HTTPS or SSH address are listed as unsupported. |
| terminal.ports_changed and a list of listening ports | done | [the ports of every terminal on the host are found, the pane's own first, and again when they change](../rex/client/forwards_tests.blood) | Forward Port… lists the ports that programs on another computer listen on and follows changes; it isn't offered for this computer's own terminals. |
| terminal.child_exited | done | [a session goes with its last program, and not because its last tab moved away](../rex/client/closing_tests.blood) | The pane says that the program has ended; with `tabs.closing_last = "close_session"` a session closes with its last program. |
| block.event focus (programs that follow the focus, DEC 1004) | done | [the program in the focused pane is told when it gets the focus and when it loses it](../rex/client/panes_tests.blood) |  |
| terminal.program_resume_changed (what will resume) | missing |  | Nothing shows which program will start again after the server restarts. |
| Other clients and Tailscale (client_joined, client_left, client_changed, client_connected, client_disconnected, client_connection_changed, creator_changed, tailscale_status_changed) | missing |  | The window doesn't show which other clients are connected or what Tailscale does. client_disconnected and client_connection_changed belong here too. |
| Lua events (rex.on) | not applicable |  | The server runs these scripts, whichever client is connected. |
| terminal.size_changed | not applicable |  | The size comes with the output of the terminal itself. |

## Server requests

| Feature | State | Evidence | Remarks |
|---|---|---|---|
| client_call_requested (rex.server calls to other hosts) | done | [an action on this computer calls other hosts through the window, and no other host may](../rex/client/actions_tests.blood) |  |
| client_perform_requested (rex do, remote control) | done | [another program hears of its action once it is done, or why it failed](../rex/client/actions_tests.blood) | Programs on another host may do this only with `remote_control = true` for that host in config.toml. |
| rex.ui.input prompt | done | [a typed answer goes back exactly as it is](../rex/panels/questions_tests.blood) | Without a label from the script the button says Continue. |
| Which host a prompt comes from | done | [a question of another computer says whose it is](../rex/panels/questions_tests.blood) | Only a question from another computer names its host. |
| client_prompt_ended, unknown kinds and several prompts at once | done | [questions that arrive together are asked in turn](../rex/panels/questions_tests.blood) | Questions that arrive together are asked one after the other. |
| Client actions queued by a script's action | done | [a custom action goes on in the tab that it opens](../rex/client/actions_tests.blood) |  |
| rex.ui.pick prompt | partial | [a list to pick from says what its field is for, and starts with the script's text and icons](../rex/panels/questions_tests.blood) | In a list with several choices, Tab ticks an item and Enter confirms. With nothing ticked, Enter answers with the chosen row instead of an empty list; tick and untick one for that. |

## Keyboard shortcuts

| Feature | State | Evidence | Remarks |
|---|---|---|---|
| rex.bind with an action and arguments | done | [later layers and later bindings win](../rex/keys/table_tests.blood) | Shortcuts can also be set in config.toml, under shortcuts.bindings, or changed in the app. |
| Finding actions: `rex -C LABEL actions`, `rex keymap` | done | [a keymap request carries actions and layers](../rex/wire/ask_tests.blood) | The label is the computer's name, or client.label in config.toml. |
| rex.unbind and shortcuts.removals | done | [a removal takes one chord or sequence from the layers beneath it](../rex/keys/table_tests.blood) | config.toml can do it too, under shortcuts.removals. |
| Order of places a shortcut comes from | done | [shortcuts changed in the app are above Rex's own and below the file's](../rex/config/state_tests.blood) | config.toml wins, then what you changed in the app, then init.lua, then rex-blood's own shortcuts. |
| Change Shortcut… in the app | done | [a shortcut gets the keys that are pressed](../rex/panels/recording_tests.blood) | Click a shortcut in Settings and press the new keys; one with the Super key has to go into config.toml. |
| Listing and removing bindings from init.lua: rex.bindings, rex.modes, rex.unbind(binding) | done | [the server puts rex-blood's shortcuts together with those of its config](../rex/client/keymaps_tests.blood) | The Rex server does this itself, and rex-blood gets the result. |
| How keys are written | partial | [a shortcut for a place fires on that key and one for a character on the key that types it, on any layout](../rex/keys/layout_tests.blood) | [KeyA] is the place on the keyboard on any layout, but keypad keys, such as [Numpad1], can't be named. |
| Binding a Lua function | partial | [a function in init.lua runs from its keys](../rex/client/keymaps_tests.blood) | A function in this computer's init.lua doesn't run in sessions on other hosts; a custom action does. |

## Default shortcuts

| Feature | State | Evidence | Remarks |
|---|---|---|---|
| The Mac's default keys, with Alt for Cmd and Ctrl+Alt for Option+Cmd | partial | [the Linux defaults all work and leave Super alone](../rex/keys/table_tests.blood) | Alt+Y does nothing; Ctrl+Alt+F is full screen, so the filter has Alt+Shift+F; Insert Path has Ctrl+Alt+I; Alt with Left and Right goes to the ends of the line, like Cmd on the Mac, so Ctrl with them goes by words. |

## Key sequences

| Feature | State | Evidence | Remarks |
|---|---|---|---|
| Sequences of two or more keys | done | [a sequence runs its action at the last key](../rex/keys/matcher_tests.blood) |  |
| A key bound both alone and as the start of a sequence | done | [the higher of a shortcut and a sequence on one key wins](../rex/keys/matcher_tests.blood) | The warning is on the Shortcuts and Diagnostics pages of the settings. |
| Removing a sequence | done | [a removal takes one chord or sequence from the layers beneath it](../rex/keys/table_tests.blood) |  |
| A Lua function on a sequence (ev.prefix) | done | [the prefix keeps the server's spelling](../rex/keys/matcher_tests.blood) |  |

## Key modes

| Feature | State | Evidence | Remarks |
|---|---|---|---|
| Bindings in a mode, entering and leaving | done | [a mode of the config holds until it is left, and keeps other keys from the terminal](../rex/client/keymaps_tests.blood) |  |
| Exclusive modes | done | [an exclusive mode swallows typing until Escape](../rex/keys/matcher_tests.blood) | Set with rex.mode in init.lua, or under shortcuts.modes in config.toml. |
| Removing bindings in a mode | done | [removing a key in a mode blocks it there](../rex/keys/table_tests.blood) |  |

## Actions: Keys

| Feature | State | Evidence | Remarks |
|---|---|---|---|
| Send key and forward key<br>`pane.send_key`, `client.key.forward` | done | [a shortcut can press another key in the terminal](../rex/client/commands_tests.blood)<br>[keys bound to a Lua function are forwarded](../rex/keys/matcher_tests.blood) | Alt+Backspace, Alt+Left and Alt+Right send Ctrl+U, Ctrl+A and Ctrl+E. |
| Modes<br>`client.mode.enter`, `client.mode.exit`, `client.mode.exit_all` | done | [a mode is entered from the palette, and an unknown one says so](../rex/client/keymaps_tests.blood) |  |
| Show key hints<br>`client.key_hints.show` | done | [what can follow shows after the first key of a sequence and in a mode, unless the config says no](../rex/app/hints_tests.blood) | Hints appear by themselves when a sequence starts. With shortcuts.show_hints off, this action shows them on request. |
| Move in lists<br>`client.list.next`, `client.list.previous` | missing |  | Arrows and Ctrl with N, P, J or K move in lists, but other keys can't be bound. |

## Rex config

| Feature | State | Evidence | Remarks |
|---|---|---|---|
| init.lua shortcuts, removals, modes and actions in the client | done | [the server puts rex-blood's shortcuts together with those of its config](../rex/client/keymaps_tests.blood) | config.toml and the app can add shortcuts on top. |
| Reload: `rex config reload`, client.config.reload | done | [reading the config again asks this computer's server to do so too, once](../rex/app/commands_tests.blood) | Reload Config reads rex-blood's config and this computer's init.lua again; for another host's init.lua, run `rex config reload` there. |
| Mistakes in the Rex config shown in the client | done | [problems with shortcuts name where they are](../rex/client/keymaps_tests.blood) | They are on the Diagnostics page, which Alt+Shift+, opens. |
| client.config.copy_path | done | Looked at | Another command copies the path of rex-blood's own config. |

## Custom actions

| Feature | State | Evidence | Remarks |
|---|---|---|---|
| Bind actions of init.lua to keys | done | [a function in init.lua runs from its keys](../rex/client/keymaps_tests.blood) |  |
| Custom actions in the palette | done | [a server's own action has its category, its description and its arguments](../rex/panels/palette_tests.blood) |  |
| Custom actions that need arguments | done | [an action asks for each argument that it needs, by its kind, and then runs](../rex/panels/arguments_tests.blood) | The palette asks for each required argument in turn; optional ones are left out. |
| Context, errors and problems in the config | done | [problems with shortcuts name where they are](../rex/client/keymaps_tests.blood) | Problems are listed in Settings, under Shortcuts and Diagnostics. |
| Asking for input (rex.ui) | done | [a question is asked once and answered once](../rex/client/actions_tests.blood) |  |
| Client actions queued by a custom action (rex.client.queue) | partial | [a custom action goes on in the tab that it opens](../rex/client/actions_tests.blood) | Every action that rex-blood has can be queued, many settings among them; others, such as moving copy mode's cursor, give a warning. |

## Running actions from outside

| Feature | State | Evidence | Remarks |
|---|---|---|---|
| rex do and other programs<br>`client.perform` | done | [another program hears of its action once it is done, or why it failed](../rex/client/actions_tests.blood) | This computer's server may do it unless that is turned off; other hosts have to be allowed first. |

## Settings: Appearance

| Feature | State | Evidence | Remarks |
|---|---|---|---|
| Color scheme: appearance.mode | done | [the window follows the desktop between light and dark, unless the config picks one](../rex/app/app_tests.blood) | The setting is called appearance.mode and takes system, light or dark. |
| Window transparency: appearance.background_opacity | done | [a see-through window has one layer of colour everywhere, and an opaque one is painted as before](../rex/chrome/view_tests.blood) | The setting is appearance.background_opacity, from 0 to 1. |
| Use system appearance when inactive | partial | Looked at | Only the pane headers dim while another window is in front, which can be turned off. |
| Tint with theme | missing |  | The window always takes the colours of the theme, which is the Mac's default. |
| Enable advanced customization | missing |  | There is only one such setting here, the opacity. |
| Background blur | missing |  | Some compositors, such as Hyprland, can blur what is behind a see-through window themselves. |
| Specular highlights | missing |  |  |
| Interface style | not applicable |  | Glass is a material of macOS; rex-blood has one flat look. |
| Background saturation | not applicable |  | On Wayland a window can't change how the desktop behind it looks. |
| Background brightness | not applicable |  | On Wayland a window can't change how the desktop behind it looks. |

## Settings: Themes

| Feature | State | Evidence | Remarks |
|---|---|---|---|
| Light theme: appearance.light_theme | done | [themes from files come last, after those that suit the mode, and can be tried and kept](../rex/panels/themes_tests.blood) | Any built-in theme or one of your own from a Ghostty or iTerm2 file, with a preview. |
| Dark theme: appearance.dark_theme | done | [moving through the themes tries them, and Escape goes back](../rex/panels/themes_tests.blood) | Any built-in theme or one of your own from a file, with a preview; the default is Catppuccin Mocha instead of Merino Dark. |
| Import Theme | done | [an imported theme is copied and used for the mode on show](../rex/app/theme_files_tests.blood) | Import Theme File…, in the palette and the list of themes, reads a Ghostty or iTerm2 file and writes a Ghostty theme with its 16 colours to rex-blood's own folder. |
| Theme editor: new, edit, duplicate and delete a theme | partial | [a theme file beside the config is a theme like any other, and is read again when it changes](../rex/app/theme_files_tests.blood) | There is no editor in the app; a theme is a file you write, copy or delete yourself, and changes show within a second. |
| Use extended theme palette (light) | missing |  | Themes have 16 colours here; colours 16 to 255 are always those of xterm. |
| Use extended theme palette (dark) | missing |  | Themes have 16 colours here; colours 16 to 255 are always those of xterm. |

## Actions: View

| Feature | State | Evidence | Remarks |
|---|---|---|---|
| Go back and forward<br>`client.navigate.back`, `client.navigate.forward` | done | [going back and forward follows where the focus has been](../rex/client/shown_tests.blood) | The shortcuts are Ctrl+Alt+[ and Ctrl+Alt+]. |
| Font size<br>`client.font.increase`, `client.font.decrease`, `client.font.reset` | done | Looked at | Alt with =, - and 0; the change lasts until the window closes. |
| Toggle sidebar<br>`client.sidebar.toggle` | done | [a setting changed in the app is saved, unless the config file has it](../rex/app/app_tests.blood) | The shortcuts are Alt+/ and Ctrl+Shift+B. |
| Toggle activity<br>`client.sidebar.activity.toggle` | done | [each agent of a tab has a row of its own that goes to its pane, and those that are idle are at the end](../rex/app/activity_tests.blood) | Alt+period lists what programs do on every host, with the idle ones last; a setting leaves those out. |
| Group the activity<br>`client.sidebar.activity.by_session`, `client.sidebar.activity.by_priority` | done | [the order of the activity stays for the next start, and choosing one by its command shows the view](../rex/app/activity_tests.blood) | The two actions and the two buttons above the list switch the order, which is remembered. |
| Focus tab filter<br>`client.sidebar.filter.focus` | done | [the filter has the keyboard, narrows as it is typed into and goes to what is chosen](../rex/app/sidebar_tests.blood) | Alt+Shift+F opens a field that narrows the sidebar to matching hosts, sessions and tabs; Enter goes to the chosen one. |
| Toggle toolbar layout<br>`client.tab_style.toggle` | done | Looked at | Alt+Shift+S moves the tabs between the sidebar and the top. |
| Reveal toolbar<br>`client.toolbar.reveal` | done | [a hidden bar is revealed over the panes for a moment, and one on show is hidden](../rex/app/commands_tests.blood) |  |
| Reveal pane header<br>`client.pane_header.reveal` | done | [the hidden header of the focused pane is revealed for a moment, and headers on show are hidden](../rex/app/commands_tests.blood) |  |
| Change theme<br>`client.theme.change` | done | [a name that several themes have lists them and tries the first, also over a chooser that is open](../rex/panels/themes_tests.blood)<br>[a part of a theme's name finds the theme it is the start of, or else those that have its words](../rex/look/theme_file_tests.blood) |  |
| Import theme<br>`client.theme.import` | done | [an imported theme is copied and used for the mode on show](../rex/app/theme_files_tests.blood) | Reads a Ghostty theme or an iTerm2 colour file and uses it at once; without a path it asks for one. |
| Switch light and dark<br>`client.appearance.switch_mode` | done | [light and dark are switched for good](../rex/app/commands_tests.blood) |  |
| Copy config file path<br>`client.config.copy_path` | done | Looked at | The path of rex-blood's own config file has an action of its own. |
| Reload config<br>`client.config.reload` | done | [the config of a server on this computer is read again with ours](../rex/client/commands_tests.blood) | It also reads rex-blood's own config again. |

## Window

| Feature | State | Evidence | Remarks |
|---|---|---|---|
| Window title | done | [the window's title names the host as soon as there is more than one](../rex/app/app_tests.blood) |  |
| Back and forward with the mouse's side buttons | done | [the side buttons of the mouse go back and forward, also where a program follows the mouse](../rex/app/transfers_tests.blood) | They go through the panes you were in, also where a program follows the mouse. |
| Notices in the window | done | [a message about an error goes by itself, later than another](../rex/app/app_tests.blood) | They go away by themselves, errors after 15 seconds. |
| Tooltips | partial | [a tip names the shortcut of its button, and goes when a key is pressed](../rex/chrome/activity_tests.blood) | Icon buttons, statuses, shortcuts and cut-off names are explained, but not the buttons of the find bar or names cut off in pane headers. |
| Several windows, tearing off a tab, quick terminal | partial | [a new window is another run of this program](../rex/app/commands_tests.blood) | New Window (Alt+Shift+N) opens another, and a compositor can make one a drop-down terminal. A tab can't be torn off into its own window. |

## Actions: Window

| Feature | State | Evidence | Remarks |
|---|---|---|---|
| New window<br>`client.window.new` | done | [a new window is another run of this program](../rex/app/commands_tests.blood) | Alt+Shift+N opens another window, which is a process of its own and begins with the same session. |
| Close window<br>`client.window.close` | done | [the newest notice is dismissed first, and the window closes with everything left running](../rex/app/commands_tests.blood) | The shortcut is Alt+Shift+W. |
| Full screen<br>`client.window.fullscreen.toggle` | done | Looked at | The shortcut is Ctrl+Alt+F. |
| Close<br>`client.close` | partial | [the question before closing stays when the key that asked goes up](../rex/app/app_tests.blood) | Alt+W closes an open panel, the pane or the tab, but never the window. |

## Actions: App

| Feature | State | Evidence | Remarks |
|---|---|---|---|
| Command palette and settings<br>`client.palette.toggle`, `client.settings` | done | [every command of the window's own opens its panel](../rex/panels/panels_tests.blood) | Alt+Shift+P and Alt+comma open them; Ctrl+Shift+P and Ctrl+comma do too. |
| Copy version info<br>`client.version.copy` | done | [what a person copies about the window is on the clipboard, and what others may see has no names](../rex/app/commands_tests.blood) |  |
| Copy debug info<br>`client.debug.copy` | done | [what a person copies about the window is on the clipboard, and what others may see has no names](../rex/app/commands_tests.blood) | The report names no host, session or program. |
| Dismiss notice<br>`client.notice.dismiss` | done | [the newest notice is dismissed first, and the window closes with everything left running](../rex/app/commands_tests.blood) | Alt+Shift+period dismisses the newest notice first. |
| Edit shortcuts in the app<br>`client.shortcuts.edit` | done | [a shortcut gets the keys that are pressed](../rex/panels/recording_tests.blood) | Change Shortcut lists them all: choose one, press its new keys and Enter. Those set in config.toml can only be changed there. |
| Open URL<br>`client.url.open` | done | [web links open at once, other programs are asked about and nonsense isn't opened](../rex/app/app_tests.blood) | Web and mail addresses open at once; other kinds ask first. |
| Diagnostics view<br>`client.diagnostics` | partial | [diagnostics has every problem, and copies them as text](../rex/panels/settings_tests.blood) | Shows problems with configs, shortcuts and connections; versions and hosts are on the Hosts page and in the copied report, and logs nowhere. |
| Quick terminal<br>`client.quick_terminal.toggle` | partial | Looked at in Hyprland and Sway | The compositor shows and hides it, as docs/desktop.md describes for Hyprland and Sway; there is no action for it, nor any of its settings. |
| Built-in actions that need an argument in the palette, such as client.tab.goto, pane.resize and client.url.open | partial | [an action that needs arguments is offered with what to ask for, while it has something to act on](../rex/client/commands_tests.blood) | The palette asks for a tab's number, a key or an address, but leaves out settings that take a number or text, such as font size. |
| Onboarding session<br>`client.onboarding` | missing |  |  |
| Toggle visibility<br>`client.visibility.toggle` | missing |  | Hiding a window is left to the compositor, such as with a special workspace. |
| Pair a device with a QR code<br>`client.pair_device` | missing |  |  |
| Install Rex for agents<br>`client.agents.setup` | missing |  | The rex command line tool does the same. |
| Restart server<br>`client.server.restart` | missing |  | The server has to be restarted from a terminal. |
| Grant system permissions<br>`client.permissions` | not applicable |  | Linux has no permissions of this kind to grant. |
| App updates<br>`client.update.accept`, `client.update.accept_when_idle`, `client.update.check`, `client.update.status`, … | not applicable |  | rex-blood is a Nix package and is updated through its flake. |

## Settings: how they work

| Feature | State | Evidence | Remarks |
|---|---|---|---|
| Settings panel and config.toml together | done | [a managed setting is marked, explained and left alone](../rex/panels/settings_tests.blood) | A setting in config.toml, or in rex-blood's own init.lua, wins and is marked Managed in Settings. |
| client.setting.* actions (about 90 of them) | partial | [an action changes a setting for good, unless the config file has it](../rex/app/app_tests.blood) | 43 of the 88 work, from a shortcut, the palette or `rex do`; nearly all the others are for settings that rex-blood doesn't have. |
| Settings from the server's Rex config (init.lua, rex.set) | not applicable |  | The server applies these settings itself, whichever client is connected. For those of rex-blood, rex.set goes into its own init.lua. |

## Settings: General

| Feature | State | Evidence | Remarks |
|---|---|---|---|
| Label: client.label | done | [servers hear the new name of this client at once, and again when they are back](../rex/client/kept_tests.blood) | client.label or a field in the settings. Servers that are connected hear a new name at once, the others when they are back. |
| Remote Control: client.remote_control | done | [other programs run actions here only when the config lets them](../rex/client/actions_tests.blood) | client.remote_control, for programs that use this computer's own server. Every other host has a setting of its own. |
| Open Rex at login | missing |  | The autostart of your desktop does it, such as exec-once in Hyprland. |
| Software Update | not applicable |  | Your package manager updates it. |
| Update Channel | not applicable |  | Your package manager updates it. |
| App Icon | not applicable |  | The icon theme of the desktop decides this. |
| Show app icon | not applicable |  | There is no Dock or menu bar. |
| Show a window when Rex opens | not applicable |  | Without a Dock there would be nothing to open a window from. |

## Actions: Settings

| Feature | State | Evidence | Remarks |
|---|---|---|---|
| Interface settings as actions<br>`client.setting.interface.appearance.scheme`, `.appearance.tint`, `.toolbar.layout`, `.toolbar.auto_hide_toolbar`, … | partial | [an action changes a setting for good, unless the config file has it](../rex/app/app_tests.blood) | 17 of 29 work, numbers not from the palette; toolbar hiding, tint, animation, sidebar text size and more are missing. |
| Terminal settings as actions<br>`client.setting.terminal.typography.font`, `.typography.size`, `.typography.style`, `.typography.line_height`, … | partial | [every official action for a setting changes one that is here](../rex/config/state_setting_tests.blood) | 16 of 32 work, numbers and text not from the palette; missing are font style, spacing, cursor shaders, selection colours, smooth scrolling and default folder. |
| Notification settings as actions<br>`client.setting.notifications.overview.position`, `.activity.tab_activity`, `.activity.idle_in_activity`, `.activity.system_notifications`, … | partial | [a status has its notification and, while it works, its word on tabs](../rex/keys/settings_tests.blood) | 8 of 11 work from keys, the palette, rex do and Lua; the position of messages, sounds and their volume are missing. |
| Theme palettes as actions<br>`client.setting.themes.light.palette`, `client.setting.themes.light.extended_palette`, `client.setting.themes.dark.palette`, `client.setting.themes.dark.extended_palette` | partial | [an action changes a setting for good, unless the config file has it](../rex/app/app_tests.blood) | The light and dark theme can be set by name, though not from the palette; switching a theme's extended palette is missing. |
| SSH and developer settings as actions<br>`client.setting.remote_hosts.ssh.agent`, `client.setting.remote_hosts.ssh.custom_path`, `client.setting.developer.mode.enabled`, `client.setting.developer.experimental.terminal_anchor`, `client.setting.developer.experimental.new_quick_switcher` | missing |  | rex-blood has no SSH connections, developer mode or experiments of its own. |
| Mac-only settings<br>`client.setting.notifications.activity.dock_badge`, `client.setting.interface.app_icon.selection`, `client.setting.interface.app_icon.show_app_icon`, `client.setting.interface.launch.show_window`, … | not applicable |  | They set the Dock, the app icon and other things that only a Mac has. |

## Settings: Quick Terminal

| Feature | State | Evidence | Remarks |
|---|---|---|---|
| Shortcut | partial | Looked at in Hyprland and Sway | A key of your compositor shows and hides a drop-down window, as docs/desktop.md explains for Hyprland and Sway. The app has no shortcut for it. |
| Host | partial | Looked at in Sway | Started with --server NAME beside --app-id, the drop-down window opens on that host. The app has no setting for it. |
| Toolbar | partial | Looked at | panes.headers in a config file of its own, given to the drop-down window with --config. The app has no setting for it. |
| Pin to | partial | Looked at in Hyprland and Sway | Set the place in your compositor's rule, as docs/desktop.md shows for the top edge. The app has no setting for it. |
| Width | partial | Looked at in Hyprland and Sway | Set it in your compositor's rule, as docs/desktop.md shows. The app has no setting for it. |
| Height | partial | Looked at in Hyprland and Sway | Set it in your compositor's rule, as docs/desktop.md shows. The app has no setting for it. |
| Style | partial | Looked at | Start the drop-down window with --config and a file of its own to give it another look. The app has no setting for it. |
| Pane style | partial | Looked at | panes.density in a config file of its own, given to the drop-down window with --config. The app has no setting for it. |
| Transparency | partial | Looked at | appearance.background_opacity in a config file of its own, given to the drop-down window with --config. The app has no setting for it. |
| Close when focus is lost | missing |  | The drop-down window stays until you press its key again. |
| Open on | missing |  | Your compositor decides on which display the drop-down window opens. |
| Hide during screen sharing | not applicable |  | On Wayland only the compositor can leave a window out of screen sharing. |

## Settings: Integrations

| Feature | State | Evidence | Remarks |
|---|---|---|---|
| Integrate with available agents | missing |  | The command rex skill setup does it by hand. |
| Let agents name sessions | missing |  | A name that an agent gives a session is shown. |

## Settings: Developer

| Feature | State | Evidence | Remarks |
|---|---|---|---|
| New quick switcher | done | [before anything is typed, the panes left last come first, then those that wait, then the sessions](../rex/panels/anywhere_tests.blood) | Go to Anything (Alt+P) lists sessions, panes and agents. It is always there and needs no developer mode. Hosts that are offline are left out. |
| Advanced appearance | partial | [a see-through window has one layer of colour everywhere, and an opaque one is painted as before](../rex/chrome/view_tests.blood) | Transparency is an ordinary setting. Blur is up to the compositor, and an inactive window only dims its pane headers. |
| Developer Mode | missing |  |  |
| Terminal anchoring | missing |  | Text is always at the top. |
| Connect through this server's Tailscale | missing |  | With Tailscale on this computer, tailnet hosts work over plain HTTP. |
| Use Superlogical Networking | missing |  |  |
| Local API URL | missing |  |  |
| Allowed origins | missing |  |  |
| Origin pattern | missing |  |  |
| Rex Microphone | not applicable |  | Needs an audio driver of the Mac app. |

## Accessibility

| Feature | State | Evidence | Remarks |
|---|---|---|---|
| Screen readers | missing |  | Every control has a name, but the window library's bridge to screen readers is switched off. |

## Extras

| Feature | State | Evidence | Remarks |
|---|---|---|---|
| rex-blood attach and import from Rex Rune | done | [attach shows what the terminal prints and stops at the key that leaves](../rex/app/attach_tests.blood)<br>[Rex Rune's files become a config and a state, and nothing that is there is replaced](../rex/app/files_tests.blood) | rex-blood attach shows a terminal inside another one; rex-blood import-rune takes over settings and shortcuts of Rex Rune. |
| A config in Lua | done | [the examples in TOML and in Lua give the same config, also with the settings that both only mention](../rex/app/lua_example_tests.blood)<br>[a table sets each setting in it, and of two calls the later that can be used counts](../rex/app/lua_config_tests.blood) | ~/.config/rex-blood/init.lua takes the place of config.toml, with the functions of Rex's own init.lua. |

## Settings: rex-blood's own

| Feature | State | Evidence | Remarks |
|---|---|---|---|
| terminal.images | done | [with pictures off the text stays where the server puts it, and the pictures there were are forgotten](../rex/screen/images_tests.blood) | With `terminal.images = false` the room for pictures stays empty. |
| client.local_rex_config | done | [the local config stays out of other hosts when rex-blood's config says so](../rex/client/keymaps_tests.blood) | This computer's Rex shortcuts and actions also work in sessions on other hosts, unless you turn it off. |
