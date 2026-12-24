# Architecture

rex-blood is a client. The Rex server owns sessions, tabs, layouts, terminals and custom actions;
rex-blood draws them, sends input and asks for changes. It never invents layout: every change is a
request, and the screen follows the server's next view. A few changes are shown before that view comes, see
[What is on show](#what-is-on-show).

## Packages

Ours live in `rex/`. `std/` and `pkg/` are copies of the pinned Blood source, made by `nix run .#vendor`
and kept out of Git.

| Package | Holds | Touches |
|---|---|---|
| `rex.wire` | What the server and a client say: endpoints, control messages, requests and answers, the framing of a terminal stream | nothing |
| `rex.config` | Settings from TOML or from the calls of a config in Lua, the state file, the Rex Rune importer: text in, values out | nothing |
| `rex.keys` | Chords, commands, the keymap table and its matcher | nothing |
| `rex.model` | Pane rectangles, focus and divider geometry, agent status roll-up, titles | nothing |
| `rex.look` | Themes, the palette derived from one, sizes | nothing |
| `rex.native` | libghostty-vt behind the `Snapshots` service, Lua for a config that is written in it, the call that wakes a window, and the one that drops what a terminal hasn't read yet. The only package that calls C | libghostty-vt, Lua, the terminal around `attach` |
| `rex.screen` | One terminal as a person sees it: contents, scrolling, selection, links, Find, copy mode, pictures | nothing |
| `rex.chrome` | Everything around the terminals: a `Scene` in, a picture and `Intent`s out | nothing |
| `rex.panels` | Everything that opens over the window: palette, choosers, menus, settings, questions | nothing |
| `rex.desktop` | Notifications, the colour scheme, opening links and choosing files behind the `Desktop` service, over D-Bus | the session bus |
| `rex.link` | Connections to hosts behind the `Rex` service | sockets |
| `rex.client` | Everything the app knows and decides without a window: hosts, sessions, tabs, what is attached, owned and sized, commands, shortcuts, status, notifications | servers, through `rex.link` only |
| `rex.transfer` | Files on their way to and from hosts behind the `Carrier` service, and the names and lists of files | sockets, files |
| `rex.app` | `main`, the window's loop, files, and what connects all of the above | window, files |

`rex.chrome-demo` draws invented scenes with `rex.chrome` and saves pictures of them. It isn't part of the
program.

## Threads

- The UI thread owns all application state and never waits for a socket.
- One worker thread runs every host's connections with one poller (`rex.link.work`). Connecting never
  blocks it.
- Looking up a host name blocks and decoding a big snapshot takes long, so `rex.link.help` does both, on as
  many threads as the program forks. They share one queue, and names never take the last one. A look-up
  can't be interrupted: when `Bridge.is_busy()` after `has_left()`, the program exits without joining.
- Files travel on a worker of their own (`rex.transfer.work`), in pieces of 64 KiB, so a long one never holds up
  a terminal or the window. None is ever whole in memory, apart from an image from the clipboard. When the window
  closes, that worker isn't waited for long, so `Bridge.remove_unfinished` takes away what it was still writing.
- A config in Lua that has changed runs on a thread of its own, see [The config](#the-config).
- `Rex.send` puts an order on a shared desk and wakes the worker. The worker puts events there and rings
  the `Doorbell` once, until the UI drains them.
- A pane with 2 MiB of contents and output that wasn't drained, or that waits for its snapshot to be
  decoded, isn't read until that is used up. Only that pane waits.
- `fork` can run its work on the calling thread when no other can be had. `work` and `help` notice that and
  return at once.
- SIGINT, SIGTERM and SIGHUP save the state and end the window, unless they were ignored from the start, as with
  `nohup`. A thread of its own waits for them (`heed_signals`), because the UI thread can be stuck on a compositor that
  doesn't answer. That thread ends the program itself while there is no window yet, and when the window is still there
  5 seconds after the signal. The exit status is then 128 and the signal's number. Nothing else gets these signals, so
  the window opens only once that thread waits for them. When no thread can be had, `rex-blood` says so and ends. Its
  window would never be connected then either.

## Connections

`rex.link.Machine` is one host's connections as a state machine that never touches a socket: it says which
sockets to open and what to write, and is told what arrived. The worker feeds it real sockets, the tests a
simulated server that cuts, delays, drops and rejects at random.

It takes care of what no caller should have to know:

- `session.bootstrap` is the first request, events wait for its answer, and those the answer already
  covers are dropped.
- Every call is answered exactly once: by the server, or as `NotSent`, `Lost` or `TooLong`. Nothing is
  sent twice.
- A session is attached to before its terminals are streamed.
- A terminal's socket that drops goes on where it stopped (`RESUME` with the exact byte count). When the
  server no longer has the stream, it starts over from a new snapshot.
- A request that isn't answered within 60 seconds is `Lost`, except for an action of the server's
  configuration file, which can wait for a person. A `Lost` request is never sent later: unless a pong shows
  that the server has read it, its connection is reset, and what the kernel still held is thrown away. A Unix
  socket has nothing to throw away. What was written is with the server already, which may still read it.
- Answers for an earlier try at a pane or an earlier opening of a host are ignored.
- A server or a single terminal's socket that goes silent is given up after 20 seconds, unless we have
  stopped reading it ourselves. A message that began to arrive has to end within 20 seconds too, or 30 for a
  terminal's first contents. Every 16 KiB that come give it all of that time again.
- `session.bootstrap` says which run of the server answers. Another one than before ends every stream of that
  host, and its panes take no input before they are restored from a new snapshot.
- An address counts as good once a Rex server has said hello there. One that is silent makes way for the next
  one of the same name. Terminals use the address that the host's control connection is on.

## Forwarded ports

`rex.link.Tunnels` keeps the forwards of one host, next to its `Machine` on the same thread and poller. The
window sees `Command.Forward` and `ForwardEvent`, `Client.forwards` and nothing of what follows.

What Rex does, as tried with 1.0.1:

- `session.new_block` with the flavour `com.superlogical.tunnel.dial` and `options` of `host`, `port` and
  `client_address` makes a block that no window shows, but `rex forward ls` does. It belongs to the client that
  made it, and only that one can use it.
- For each connection the client asks `data.connect` for a ticket, with `data_ref_id` `conn:NAME`, where no two
  have the same name, and the subprotocol `rex.data.bytes.v1`. The socket opens and says hello like a
  terminal's. Then every binary message is bytes of the connection.
- An empty message ends its direction, as a FIN does. When both have ended, the server closes with 1000.
  Anything else is a reset: 1001 when the host's program refused or broke off, 4000 when the block was closed.
- A block outlasts its owner, as one that nobody can use. It has to be closed, and a `block.close` that is
  followed at once by the end of the connection isn't carried out. So the goodbye waits for the answer, for a
  second at most. What a killed rex-blood left is closed with the next forward in that session. That may be
  the block of one that is only away, but it makes a new one anyway.
- The same `idempotency_key` gives the same block again for a short time. A client that comes back with its
  reconnect token still owns it. Another one can't use it, so the client's ID is part of the key.

What we make of it:

- A forward listens on 127.0.0.1 only. When the port is taken there or on `::1`, where browsers look first, it
  listens on any free one.
- `Relay` is one connection as a state machine without a socket. It holds at most 256 KiB for either side and
  what one read brought. A side that has that much waiting isn't read, so a slow reader slows the sender. What
  waits for a program that reads nothing is dropped with its forward, and the program sees a reset.
- All forwards of all hosts together carry 256 connections. The next ones wait in the listeners' queues.
  After 1 MiB in one turn of the worker, the terminals come first.
- A connection gives its place back as soon as nothing here needs it any more: both directions have ended, or the
  program has closed after it had said all. The connection itself goes on, because Rex drops what a slow program on the
  host hasn't read yet when the data socket closes. That all of it has reached the host's computer says nothing about that. So
  the client waits for the host's close, or until nothing more has arrived there for 120 seconds, and then closes with
  1000 itself. What the host says to a program that is gone is dropped. One host has at most 128 such connections. The one
  that was still for longest makes way for another.
- A program here that has said all it wanted may still wait for its answer, and to our socket one that has closed
  altogether looks the same. The kernel knows better, because no process holds the other end any more. So `is_deserted`
  asks it every second (`sock_diag`) for as long as nothing is read from the program. Where the kernel can't be asked, TCP
  keepalive notices it after 60 to 80 seconds.
- When the host's connection is lost, the connections are reset. The listener stays, and who connects waits
  there until the host is back with a new block. A forward that wasn't ready yet is given up, and the window says so.
- `com.superlogical.terminal.ports` tells of one terminal only. The chooser asks up to 100 terminals of the
  host, and again after `ports_changed`, for as long as it is open.

## A pane, from the server to the screen

Ticket, terminal socket, Ghostty snapshot, `Snapshots.decode`, VT into Blood's `vt`, then the live stream.
Rex's own messages in the stream carry a nonce, so a program can't forge them; `rex.wire.TerminalStream`
takes them out and turns them into events at the exact byte where they apply. The size in them is the only
thing that changes a pane's grid.

A snapshot this build can't read is replaced by `com.superlogical.terminal.format`, which can repeat
output that arrives while attaching. The pane is marked as inexact. At most 64 MiB of VT are restored. Above
that, scrollback is left out and the pane is inexact too.

libghostty-vt writes a terminal as text without its pictures, so `rex.native` reads those from the records
of the snapshot (`pictures.blood`) and writes them between the lines of the text. The records are those of
snapshot version 1. `agreement_tests.blood` and `pictures_tests.blood` compare Ghostty and `vt` over random
programs.

At most 256 pictures come back, with 64 MiB of pixels, for which a terminal has room here
(`rex.wire.PICTURE_BYTES`). Those that are shown somewhere come before the others, and then the newest. A picture
or frame of more than 48 MiB stays away, because no command can bring it.

A snapshot may list 262,144 things: its records, and the pictures, frames and placements in them. One that lists more,
or whose records of pictures make no sense, loses all pictures and keeps its text. Those records are taken out before
libghostty-vt reads it, which has no such limit.

A snapshot may have 384 MiB. Rex keeps up to 128 MiB of pictures for each of the two screens and about 64 MiB of
scrollback, so none gets there today. A longer one ends the pane with a message at the first try, because a new
stream would begin with it too.

The server's terminal has already answered every query a program made, so whatever Blood's `vt` wants to
reply is dropped.

Copy mode, Find and a drag know rows by number. `Screen.lost_rows` tells how far the numbers moved up because rows
left the history. `vt.Terminal.renumbered` counts what gives every number another row: the other screen, a reset,
another width. The first two end copy mode and a drag, also when a program is back within one piece of output, and so
does a terminal that the server sends anew. But while a program shows the other screen, the rows of the primary one stay
as they are. So copy mode there goes on, and a drag in it too, until a reset, which `vt.Screen.reflow_gen` tells apart.
The terminal stays on the primary screen meanwhile, except while it takes in output. Leaving copy mode shows the
program's screen and ends a drag. After all of them Find hides its marks until it has searched again.

A program can hold back a frame until it is whole (mode 2026), for a second at most. The picture on show is an older one
then, and rows are pointed at and copied as they are in it. That can't be done when it is of the other screen or begins
with rows that are gone. So choosing rows ends such a frame (`Screen.catch_up`), and so do another size and leaving copy
mode for the program's screen. Under copy mode the primary screen is held apart from the program's: when a program goes to
the other screen in the middle of a frame, what it wrote before stays out of sight until the frame is whole.

History out of sight is compressed while nothing happens, and reading one cell of a compressed page unpacks all of
it. What reads more than a few cells there has to unpack the history first, as `Screen.steered` and
`Screen.unpack_line` do.

An address is shown to a person through `rex.screen.shown_address`, in the line below a terminal and in the question
before an unusual link. The host that will be asked is always in it, and what stands before an `@` is left out unless
it is a plain user name. The questions before a file is opened or fetched show its path through
`shown_path_in_lines`, which keeps the end of the file's name.

## `rex-blood attach`

One terminal of a session in the terminal that the person is in. `Attach` is a state machine like the others, and
`attach_run.blood` gives it the real terminal.

- It draws cell by cell from a `vt.Terminal`, so none of the program's margins, wrapping or character sets reach the
  terminal around it. What `draw` can turn on, `LEAVE` turns off. Leaving, a signal, an error and the end of the
  program all go the same way back.
- What the person types goes to the program as it is, because the terminal around it was told the program's modes.
  For the mouse it is always asked for SGR reports, the only form with room for any column. A program that reads
  another form gets clicks through `block.event`, as from the window, and the server writes them in that form.
  `first_part` tells keys, clicks, pastes, focus reports and answers apart, and only by as much as that takes. An
  answer that looks like a key, such as the one for the cursor in the first row, goes to the program.
- An Escape alone waits 20 ms for the rest of a key. Three bytes or more wait a second, because over a network an
  answer, a click or the start of a paste can come in parts. When the rest doesn't come, or a control key comes in its
  place, what there is of it is typed after all, unless it can hardly be anything but the beginning of an answer or a
  click (`is_cut_answer`). That is dropped without a word. Of an answer over 4 KB only its end is looked for. All this
  goes on while the connection to the server drops and comes back, of which the terminal around it knows nothing.
- Looking at a terminal takes it only when nobody has it (`own_block` with `request`). The server refuses that before
  it has answered `session.attach`, so `attach` asks once input can reach the program, at the start and whenever a
  dropped connection is back. A key, a paste or a press takes the terminal from another client. Until then a larger one
  is cut to the rows around its cursor, and clicks aren't sent while these aren't the first ones.
- It refuses to show the terminal that it runs in, because each picture would change what there is to draw. Every
  picture carries a mark that shows nothing, and the terminal that prints it, in one piece or several, is that one, also
  when it prints a log of this `attach`. `REX_BLOCK` can't tell, because a window opened from there inherits it, and
  `ssh` and `sudo` drop it. It only counts inside tmux, screen, zellij and the terminals of Neovim, Vim and Emacs, which
  draw anew what is printed in them and don't hand the mark on.
- Ctrl+] in a paste belongs to it. After a second of silence it leaves all the same. A paste that the connection cut
  isn't gone on with, or its lines could run as commands. The program gets the end of it instead. It gets a second
  end when the first may have been lost, because a shell takes every key for a part of the paste until then.
- Input that didn't reach the program is dropped, and the last row says so until the next key.
- Output never waits, or a terminal that reads nothing would hold up signals and the key that leaves too. `open_paper`
  opens the terminal once more for that, because `O_NONBLOCK` on descriptor 1 would hold for the shell as well. After
  `su other -c` it can't be opened, and a terminal that reads nothing does hold `attach` up then. A terminal that is
  behind gets the newest picture next. When it ends, what wasn't read yet is dropped.
- The end waits for the answer to `disown_block`, for a second at most. The next client in line gets the terminal and
  sets its size.

## What is on show

`rex.client.Client` is the application without its window. The window tells it what a person did and what
`rex.link` heard, and does what comes back as `Effect`s: draw again, restore a terminal, notify, copy, ask.
Its tests run it against a small Rex server that lives in the tests.

Each session has two views: the server's, and that one with every wish still on its way put in. A wish is a
change whose result is certain enough to show at once: another tab or focus, zoom, a split's ratio, a floating
pane's place, bringing one back. It goes away when the server refuses it, when a view with its revision comes,
or after 8 seconds. New, closed and moved panes appear when the server has them.

A tiled pane can be carried by its header. `rex/chrome/carry.blood` decides where it lands and draws that,
`rex/app/carry.blood` holds it while the button is down, and `Client.put_down` asks the server once. The layout
changes when the server says so. The place follows from the picture and the pointer and is remembered nowhere else. So
when the window changes under a pointer that rests, a second frame shows the new place, and a release before that frame
counts for the new place too.

The order of the sessions is each server's, and a session dragged elsewhere (`Client.move_session`) is such a wish
too. When moves cross, the client asks for the server's list again, and that one counts. The order of the hosts
(`Client.order_hosts`) is this app's own.

A host that the person disconnected is `Phase.Parted`: nobody connects it again until they ask for that or add it
anew. Two hosts may have one name, so whatever names a host goes by its address. `Client.kept` is what the client
wants remembered: the disconnected hosts, the muted tabs and the order of the hosts. The app puts it in
`state.toml` whenever it changes and hands it back with `Setup.kept` at the next start. A muted tab is forgotten
once its host is connected and no longer has it.

After every event `settle` compares what is shown with what was asked for: it attaches to the session, opens
the terminals of the tab, claims and sizes them, and marks their status as seen. The 24 terminals shown last
stay attached, so going back to one is instant.

After a reconnect the old views stay until the new ones are there. Names, folders and programs told before the
break stay on show too, but what is decided from them counts them as unknown until the server says them again.

When a pane comes or goes in a session that this window is attached to, `rex.model.keep_even` says which splits
to even out (`panes.autobalance`). A split that wasn't even before was dragged to where it is, and a new one that
isn't in the middle was asked for like that, so both are left alone.

A tab without a name of its own is called after its focused pane: the title a program set for itself, or else the
program and its folder. The title counts as the shell's when the process that set it is the shell the terminal
began with, or when that shell is back at its prompt (`tabs.prefer_generated_titles`).

## Closing

A pane, a tab, a session and several panes or tabs all close one way. `Client.closing(command)` says what a command means now, with its
IDs: a `Closing`. `Client.question(what)` says what to ask first, if anything, and `Client.close(what)` closes
exactly that, wherever the focus is by then. A close that comes from a shortcut, a custom action or another
program goes back to the window as `Effect.Close(what)`, so nothing gets around the question. Another program hears
that it is done once the server has closed it, and after 9 seconds that nobody has agreed.

The server keeps for undo only what a client closes in a session it is attached to, and only for that
connection. A tab or a session in the background is therefore attached to first and closed once that is
answered. When attaching fails it stays open. Undo offers only what this connection closed, and for no longer
than the server keeps it. A server with API 33 or newer is told how long that should be (`closing.undo`), at most 10
minutes. An older one, and one that hasn't said which it has, counts as keeping it for a minute. The message that
something has closed names the shortcut in force for undo.

With `tabs.closing_last = "close_session"` closing the last tab or its last pane is closing the session, with that
question and that undo. A session whose programs have all ended by themselves is closed as well. One whose last tab
moved elsewhere, or was closed by another client, stays.

## Panels

`Panels.open` opens what a command of the window asks for, and closes it when it is on top already. It takes the place
of everything else that is open, as if that had been left with Escape, so a theme that was only tried is taken back.
Only questions of scripts stay under it, because an action waits for their answers. What a panel opens itself, such as
the list of themes from the settings, lies on top of it. The shortcuts of these commands work over any panel, and so do
those for full screen, for inserting a file and for what asks which host to use. The keys of all others go to the panel.

## Input

Every key goes to the server as `client.key` with the pane it is meant for, or runs a command of ours when
the keymap says so. The server runs a Lua function bound to the key, or hands the key to the program: that
is how Ctrl+H/J/K/L reach Neovim and fzf. Paste, mouse and wheel go through `block.event`. All of these are
handled in the order they were sent; `terminal.write` is not, so it isn't used.

Input goes through `Command.Input`, which the connection itself refuses while the host isn't online or the
pane isn't live and restored. It isn't kept for later, with one exception. Who presses a shortcut for a new
pane and types on means the new pane. From the request until its terminal is open, `rex.client` keeps
everything meant for the focused pane, in order: keys, text, pastes and commands. After 10 seconds, or when
another client has taken the focus by then, it is dropped, and a message says so. It is let go without one when the
person clicks or turns to another pane. Moving the pointer doesn't count as turning, so
`panes.focus_follows_mouse` does nothing while a pane opens.

A key that is held down belongs to the pane that got its press. That pane gets the release too, or one that
`rex.client` makes up when it loses the focus first. A repeat never reaches a pane that didn't get the press.

## Size and ownership

A terminal has the size its owner gives it. When the window gets the focus or shows another tab, it claims
the panes on screen, once. A key, click or paste claims the pane it goes to. A release, scrolling, selecting and
hovering claim nothing, and neither does losing a pane to another client, or two clients would fight over
it. A pane on screen that nobody owns is claimed while the window has the focus. Only an owner sends a size,
at most 25 a second while the window is dragged. Anyone else draws the grid as it is.

## The config

The config is TOML or Lua ([decision 14](decisions/0014-config-in-lua.md)), and one piece of code reads the settings of both
(`walk_config`). It goes over the parsed file, or over a small table for each call that the Lua made. So a setting has the
same name, limits and messages in both. Only the places differ: a call has a line and no column.

`rex.native.run_lua_config` starts a new Lua for each run. A prelude, itself in Lua, defines the global `rex` and then runs
the person's file. Its functions only write down what they were called with and where. The answer is that list of calls as
JSON, with the error that stopped the file, if one did. The prelude knows no settings, and `rex.config` never sees Lua: it
goes through the calls in order (`reload_calls`), where the last one that can be used counts.

`require`, `dofile` and `loadfile` open nothing. When they need a file that nobody has looked for yet, its path is the answer.
The run ends right there, or the person's code would take the file for one that is missing and do what it does without it.
`rex.app` reads the file through its `Fs` service and runs everything again with that, or with the reason why there is none. So
the tests can use files in memory, and what is watched is exactly what was read or looked for. A module that isn't there yet is
watched too.

A hook looks at the steps, the time, the memory and the calls every 10,000 steps. Past a limit every further step of the
person's code fails, or a `pcall` in a loop would go on. A few steps can already double a text beyond all memory, so Lua also
gets its memory from `lua_alloc`, which gives it 256 MiB at most. Nothing can stop a call into C that waits. So the window never
runs the file itself when it has changed: another thread does, one run at a time, and the window takes the result when it is
there. Until then the last config is in force. What the file prints has another thread of its own, because a terminal may take
nothing for as long as it likes. Then what the last four runs print is kept. A window that closes doesn't wait for a
config that still runs, and for one that prints a second at most. The start, `check-config` and `attach` do wait for the file,
because they need the config first.

## Keymap

See [decision 3](decisions/0003-keymap-precedence.md). Every host has its own keymap, asked for when it
connects and whenever a server says its config changed. Until it is there, and when a server says nothing for
8 seconds, rex-blood's own shortcuts work alone. Once a host has a keymap, that one stays when the server refuses a later
request, answers something that can't be read or takes longer, and the person hears of it (`Client.go_without`).

`ctrl+t` is the key that types a t, and `ctrl+[KeyT]` the one where a US keyboard has it (`Key.Place`). A press says
both, and matches either. A window can't ask what is on a key, so `rex.keys.Layout` learns it from each press
(`Client.learn_key`), and shortcuts are shown by that. Until a key says otherwise the keyboard counts as a US one.

A server knows no shortcuts that work only while Find is open, but it says which layer each one came from. So
those from rex-blood's config are in a layer of their own, `rex.keys.SEARCH_LAYER`.

For a host that isn't trusted (`Host.is_trusted`), `rex.keys.hold_back` first takes out what `Command.reach` says goes
too far. `rex.keys.put_on_top` puts the person's own layers above whatever a server answered. A request to this
computer's server for another host (`Step.Local`) carries that host's shortcuts, with the actions of blocks veiled. It
waits for that server's answer about itself (`Client.join`), which says whose a function is that both computers have.

A server works on several requests at once and goes by the one it finishes last, which can be any of them. So when two
requests for a keymap were open at a server at a time, or one carried another host's shortcuts, `ask_for_own_keymap_last`
sends that server our own once more. It goes out alone, after all of them are answered. One without an answer for 60
seconds no longer counts. Rex takes a few milliseconds for a keymap, also while a function of `init.lua` keeps it busy.

`Client.bindings` lists the shortcuts that a press can really run where the focus is. It finds out by pressing
each one's keys, on its own and in the whole keymap, so it can't disagree with the matcher. A shortcut in
rex-blood's config for an action that neither rex-blood nor any connected server has is a problem with its line, once
all of them have said what they have.

Each server gets the shortcuts of rex-blood's config and complains about all it doesn't know, though another one may have
that action or mode. Rex's problems have no codes, so `Client.on_keymap` tells these apart by their text, as Rex 1.0.1
writes it. By its text it also knows a mode that the config of this computer declares and binds nothing in. If a later Rex
writes them in another way, there can be a false alarm among the problems, and such a mode can be stricter on another host
than this computer's config says. By it, too, `take_by_name` finds out that this computer's config takes a shortcut away by
the name of a block's action, which its server saw only veiled. When that removal also took a shortcut of this computer's own,
Rex says nothing, and the other host's stays. What this computer's server says about another host's shortcuts gets that host's name and
line back, and so does what rex-blood itself can't use of them (`part_of_host`).

## Actions, status and notifications

- An action of `init.lua` runs on this computer's server when its config has it, wherever the session is, and
  otherwise on the session's host. Only this computer's server may reach other hosts through the window, and it
  may from a session here too. "This computer's server" is one that is reached over a socket file.
- What an action asks for afterwards happens in the pane it was started in. When that has gone or the person
  has turned elsewhere, it is left out, and a message says so. For a host that isn't trusted, `Client.may_follow` lets
  through only what stays in its sessions.
- A key goes by the shortcuts of the host that it is meant for (`Client.table_for_keys`): that of the pane on its way, or
  else the one on show. What a shortcut of a host that isn't trusted does waits only for a pane there.
- `url_clicked` counts as the person's click once for each press in that pane (`Client.touched`). Any other becomes a
  question in `rex.app.offer_link`. As with the clipboard, a yes counts once the person can have read it.
- An action that was chosen in the palette runs on the host that was on show then, in the session last shown there,
  also when another host is on show by the time its arguments are typed. One about a pane is refused then.
- Every server counts the questions of its scripts for itself, so a question is known by its host and its ID.
- Other programs may run actions in the window (`rex -C LABEL do ACTION`) when they are clients of this
  computer's own server ([decision 12](decisions/0012-remote-control.md)), and those of another host only with
  `remote_control` at that host. Being refused shows in the window, once a minute per host. The answer comes after a check that the pane and the session they name are there and that the action can run.
  What the window itself couldn't do, such as a theme that isn't there, it says with `Client.window_failed`.
- The status of a program comes from events. What happened before a connection is read once per terminal, the
  session on show first, at most 3 reads at a time per host. A read that fails is tried again, later each time,
  and after an `event_dropped` everything is read again. An answer never undoes an event that came after the
  question, record by record.
- A pane notifies only while the person isn't looking at it: at most once in 2 seconds with the newest text,
  and 8 times a minute per host. The rest is summed up in one notification. It is taken back
  (`Effect.Withdraw`) when the person looks at the pane, the program stops asking or the pane goes.
- The program in the focused pane is told that it got or lost the focus (`block.event` focus) when the window, the
  tab or the pane changes. A panel over the window changes nothing.
- `TabRow`, `PaneRow` and `MinimizedRow` carry what the program says about its state, and the first two also its
  name and since when. The start is known only for a state that an event told. A `TabRow` has an `Agent` for each pane
  whose program told its state. `notifications.show_in_tabs` takes away the marks (`word`, `progress`, `unread`)
  and nothing else, so the activity view shows everything either way. A muted tab has no marks and no agents. A
  `HostRow` sums up its sessions, and keeps why the host was away while it is connecting again.
- What is unread is known pane by pane: looking at a tab reads the panes that are on show in it.
- Servers are told the client's name when it connects, and at once when `client.label` changes.
- Only the focused pane of the focused window may set the clipboard. A question for it (OSC 52 with `?`) comes in the
  bytes of the terminal and no server answers it, so `Screen` hears it and `rex/app/clipboard.blood` answers, for the
  same pane only. While one question waits for the person, others are dropped. An Enter within 0.6 seconds of the
  question or of another key was typed for something else and doesn't count. After a no, the pane has to be silent for
  2 seconds before the person is asked again, or a program that asks without end would keep every key.

## Files

A terminal on this computer gets the paths of files that are pasted, dropped or chosen. A pasted image, and files for a
terminal on another host, go to that host, which types their paths there. `rex.app` (`transfers.blood`) asks for a ticket when the worker is ready for the next file, since one lasts
60 seconds, and `rex.transfer` carries the bytes. A transfer remembers its terminal by its `Spot`, because a pane can be
given up or its tab moved to another session before the last file has gone.

`upload_begin` and `download_begin` want a `ref` with a new UUID, `upload:UUID` or `download:UUID`, and answer with a
ticket. The stream is a WebSocket to `/api/data` with the subprotocol `rex.data.bytes.v1`. Its HELLO, WELCOME and REJECT
are those of a terminal's stream. After that:

- An upload is binary messages of at most 65536 bytes, exactly as many bytes as `upload_begin` was told, and then
  one empty message. The server closes with 1000 once it has the file, with 4006 when the count is wrong and with
  1009 when a message is too long. It takes 100 MiB a file and 16 uploads at once per terminal.
- A download is binary messages of at most 32768 bytes, one empty message, and a close with 1000.
- `upload_begin` can name a batch with a count and an index. The server types the paths, quoted for a shell and in
  one go, when the last file of the batch has arrived. A batch that stays incomplete types nothing, so cancelling
  or failing half way leaves the prompt alone.

`download_begin` takes a path as it is, resolves `~` and folders on its own host, and knows no line numbers or
`file://`: `without_line` and `rex.transfer.path_of` take those off first. The name in its answer is only a wish.
`safe_name` makes a plain name out of it. While it comes in, the file has no name (`O_TMPFILE`), so it goes with the
program, however that ends. Once it is whole it gets a name that isn't taken, by a link in the same folder even if that
was moved, or in one made anew if it was removed. `.Received` tells where the file really is, and that is what the
notice names and what is opened. It is copied only where it can't be linked: the folder made anew is on another file
system, the file system has no links, as a share of a FAT disk may not, or a sandbox forbids them. The copy is called
`.NAME.part` until it is whole.

On file systems without such files, such as NFS and FAT, and where there is no `/proc`, a download has its name from the
start and is removed when it fails or the window closes. If its folder was moved meanwhile, `/proc` tells where it is.
The old path is used only while it still leads to the same file.

A download that can't be written, or that is longer than 2 GiB, has failed for good, whatever the server still says.

A file goes to the address that the host's own connection is on (`rex.transfer.Addresses`, which `rex.link` answers), so
the worker looks up no names. While that connection is away it asks again for 8 seconds, and then says that the host can't
be reached. When the person disconnects the host, its transfers end at once.

What counts as sent is what the other side's kernel has acknowledged. The socket here takes megabytes of a file in
an instant, and a slow line would stand at 99 % for all the time it needs.

A file whose size changes while it is read fails, because the server was told another one. What another program
puts on the clipboard as an image comes through a pipe. The worker reads it to its end, at most 64 MiB in at most
10 seconds, before anything asks for a ticket, so a program that never finishes holds up nothing.

## The desktop

`rex.desktop.Machine` speaks D-Bus without touching a socket, as `rex.link.Machine` speaks to a server. A
second worker thread runs it. A call that isn't answered within 5 seconds is given up, and its late answer
isn't taken for another's. A notification that isn't shown within 10 seconds never is.

`Desktop.scheme` says light, dark, that the desktop doesn't say, or that its answer can still come. Only in the
last case the window holds its first frame back, for 100 ms at most.

## Config and state

`$XDG_CONFIG_HOME/rex-blood/config.toml` belongs to the person and is only read, so it can be a link into
the Nix store. `$XDG_STATE_HOME/rex-blood/state.toml` is the app's own. Theme files are in `themes/` beside
`config.toml` and in `$XDG_DATA_HOME/rex-blood/themes`. `ThemeFiles` reads them again when one changes, on the
same beat as `config.toml`, and `rex.look.read_theme_file` makes themes of them. See [config.md](config.md).

Every window has its own process, and all of them write the same `state.toml`. To save, a window locks
`state.toml.lock`, reads the file again, puts in what it changed since it last read or saved, and replaces the
file whole. In lists of hosts, sessions, tabs and shortcuts each item counts by itself. An open window doesn't take over
what another one changed. The system lets go of the lock when a process dies. A window waits at most 200 ms for it. After
that it says that the change isn't saved yet and tries again with the next one.
