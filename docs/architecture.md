# Architecture

rex-blood is a client. The Rex server owns sessions, tabs, layouts, terminals and custom actions. rex-blood draws them,
sends input and asks for changes. Every change is a request, and the window follows the server's next view.

This page says what the code can't say in one place. [reading.md](reading.md) follows a key, a byte of output and a new
tab through the files. [rex-protocol.md](rex-protocol.md) says what the server does on its side.

## Packages

A package uses only those above it in this table. One with an empty last column touches no file, socket or C library.

| Package | Holds | Touches |
|---|---|---|
| `rex.wire` | What a server and a client say to each other | |
| `rex.look` | Themes, colours and sizes | |
| `rex.keys` | Shortcuts, commands, and what a key press means | |
| `rex.model` | Where panes go, what tabs say about their programs | |
| `rex.config` | Settings, the state file, the import from Rex Rune: text in, values out | |
| `rex.native` | Every call into C: libghostty-vt, Lua and a few small ones | C libraries |
| `rex.link` | Connections to hosts, behind the service `Rex` | sockets |
| `rex.desktop` | Notifications, light or dark, links and file dialogs over D-Bus, behind `Desktop` | the session bus |
| `rex.transfer` | Files to and from hosts, behind `Carrier` | sockets, files |
| `rex.client` | What the program knows and decides, without a window | servers, through `Rex` |
| `rex.screen` | One terminal as a person sees it: scrolling, selection, Find, copy mode, pictures | |
| `rex.chrome` | Everything around the terminals: a `Scene` in, a picture and `Intent`s out | |
| `rex.panels` | What opens over the window: palette, lists, menus, settings, questions | |
| `rex.attach` | `rex-blood attach`: one terminal in the terminal that the person is in | that terminal, servers |
| `rex.app` | The program: the window, files on disk, and what connects the rest | window, files |

## Threads

- The UI thread owns all state of the application and never waits for a socket.
- `rex.link.work` runs the connections of all hosts on one thread with one poller. What would hold it up goes to three
  threads of `rex.link.help`: looking up names and decoding snapshots. Names never take the last of the three.
- `rex.desktop.work` and `rex.transfer.work` have a thread each, and so has a config in Lua ([The config](#the-config)).
- `Rex.send` puts an order into a mailbox and wakes the worker. The worker puts events there and rings a `Doorbell`,
  once until the window has taken them out. The desktop and the transfers do the same.
- A pane with a lot of output that the window hasn't taken yet isn't read any further. Only that pane waits.
- SIGINT, SIGTERM and SIGHUP save the state and end the window, unless they were ignored from the start, as with
  `nohup`. A thread of its own waits for them, because the UI thread can be stuck on a compositor that doesn't answer.
  When the window is still there after 5 seconds, that thread ends the program.
- Nothing can interrupt a look-up of a name or a config in Lua. When one still runs after the window has closed, the
  program ends without waiting for its thread.

## Connections

`Machine` in `rex.link` is one host's connections as a state machine that never touches a socket
([decision 2](decisions/0002-one-link-service.md)). It says which sockets to open and what to write, and is told what
arrived and what time it is. The worker gives it real sockets. The tests give it a simulated server that cuts, delays,
drops and refuses at random. The connection to D-Bus, forwarded ports and `rex-blood attach` are made in the same way.

It takes care of what no caller should have to know:

- Every call is answered exactly once: by the server, or with `NotSent`, `Lost` or `TooLong`. Nothing is sent twice.
- A call without an answer is `Lost` after a minute. If the server hasn't shown that it read the call, the connection is
  reset, so that it isn't carried out later. Over a Unix socket it still can be. An action of `init.lua` has no such
  limit, because it can wait for a person.
- `session.bootstrap` comes first. Events wait for its answer, and those it covers already are dropped.
- A terminal whose socket drops goes on where it stopped. It starts again from a new snapshot when the server doesn't
  have the stream any more, or when another run of the server answers.

## From the server to the screen

A terminal begins with a snapshot in Ghostty's format. libghostty-vt writes it out as text with escape sequences, which
Blood's `vt` reads ([decision 4](decisions/0004-snapshots-through-vt.md)). Pictures are missing in that text, so
`rex.native` reads them from the records of the snapshot. When a snapshot can't be read, the server's
`com.superlogical.terminal.format` takes its place, which can repeat a little output.

After that comes the output, with messages of Rex in between. They carry a number that only the server knows, so a
program can't forge them. The size in them is the only thing that changes a terminal's grid. The server's terminal has
already answered what programs ask, so the answers of `vt` are dropped.

Two things in `rex.screen` are easy to break:

- Rows are known by number, and the numbers move when rows leave the history (`Screen.lost_rows`). Copy mode, Find and a
  drag all depend on it.
- A program can hold back a frame until it is whole. What is on show then is older than what `vt` has, so
  `Screen.end_stale_frame` has to come before rows are chosen.

## What is on show

`Client` in `rex.client` is the application without its window. The window tells it what a person did and what
`rex.link` heard. Then it takes out the `Effect`s with `Client.take_effects` and carries them out: draw, restore a
terminal, notify, copy, ask. The tests run it against a small Rex server of their own.

- `Session.view` is the server's view. `Session.shown` is the same with every `PendingChange` put in: another tab or
  focus, zoom, the size of a split, the place of a floating pane. Their result is certain enough to show at once. One
  goes when the server refuses it, when a view arrives that has it, or after 8 seconds. New, closed and moved panes
  appear when the server has them.
- `Client.settle` compares what is on show with what was asked for. It attaches to the session, opens the terminals of
  the tab, claims them and gives them their size. What has to follow from any change is a step there.
- The terminals shown last stay open, so going back to one is instant. After a reconnect the old picture stays until the
  new one is there.
- A host is known by its address, because two can have the same name. One that the person disconnected
  (`Phase.Disconnected`) stays so until they connect it.
- What a program says about its state comes in events. What happened before the connection is read once for each
  terminal, and again when the server says that it dropped events.
- `Client.kept` is what the next start needs: disconnected hosts, muted tabs, the order of the hosts and the session
  shown last on each. The app writes it to `state.toml` and gives it to `Client.new`.

## Size and ownership

A terminal has the size that its owner gives it. The window claims the panes on show once, when it gets the focus or
shows another tab, and it claims a pane that gets a key, a click or a paste. Releasing a button, scrolling, selecting
and hovering claim nothing. Losing a pane to another client claims nothing either, or the two would fight over it. While
the window has the focus, a pane on show that nobody owns is claimed too. Only an owner sends a size. Anyone else draws
the grid as it is.

## Input

A key goes to the server as `client.key`, unless the shortcuts say that it is an action of the window. The server runs
the Lua function that is bound to it, or gives it to the program. That is how Ctrl+H can move the focus and still reach
Neovim.

- The connection refuses input while the terminal isn't live. It isn't kept for later, with one exception. Who asks for
  a new pane and types on means the new pane, so `rex.client` keeps that for up to 10 seconds, until the pane is there.
  It is dropped when the person or another client turns elsewhere.
- A key that is held belongs to the pane that got the press. That pane gets the release too, or one that `rex.client`
  makes up when the pane loses the focus.
- Only the focused pane of a focused window can set the clipboard. When its program asks for the clipboard, the person
  decides, and a yes counts only once they can have read the question.

## Shortcuts and actions

[Decision 3](decisions/0003-keymap-precedence.md) says which shortcut wins. Every host has a keymap of its own. The host
puts its config on top of rex-blood's defaults, and this computer's server puts its own config on top of that.
`rex.keys.apply_own_layers` then puts two layers above every answer: what was changed in the app, and rex-blood's
config. A change in the app is kept as an action with its old keys and its new ones, so that each can be taken back
alone.

- A server keeps one keymap for each connection, and [not always the one it got last](rex-protocol.md#order). So after
  two requests at a time, or one with another host's shortcuts, `Client.ask_for_own_keymap_last` sends our own once
  more, alone. Until then the actions of blocks in such a request have names that no server knows
  (`rex.keys.hide_block_actions`).
- Whether a mode is `exclusive` gets lost between servers. rex-blood's config decides, then this computer's Rex config,
  then the host's. When rex-blood can't tell whether this computer's Rex config has the mode, it is exclusive if either
  of the two says so.
- An action of `init.lua` runs on this computer's server when its config has it, and otherwise on the host of the
  session. "This computer's server" is the one that the window was started with, if it is reached over a socket file.
- What an action asks for when it is done happens in the pane that it was started in, or not at all.
- Only this computer's server may call other hosts through the window. When its action asks this window for something by
  way of another host, the window remembers what it passed on and lets in exactly that.

A host is trusted when it is this computer's server or has `remote_control` in the config
([decision 12](decisions/0012-remote-control.md)). For any other, `rex.keys.drop_untrusted` and `Client.may_follow` drop
what goes too far. A link that a server says was clicked opens without a question only once for each press in that pane,
within 2 seconds. Any other is a question, at most every 10 seconds.

## Closing

Everything that closes something goes one way ([decision 9](decisions/0009-one-way-to-close.md)). `Client.closing` says
what a command means now, as a `Closing` with IDs. `Client.question` says what to ask first, and `Client.close` closes
exactly that, wherever the focus is by then. A close that comes from a server or a shortcut goes back to the window as
`Effect.Close`, so nothing gets around the question.

The server keeps for undo only what is closed in a session that the client is attached to. So a tab in the background is
attached to first and then closed.

## Files and forwarded ports

- A terminal on this computer gets the paths of files that are pasted or dropped. For one on another host, and for a
  pasted image, the client gets a ticket from the server and `rex.transfer` carries the bytes. The server types the
  paths.
- A download has no name while it comes in (`O_TMPFILE`), so it goes with the program, however that ends. Where the file
  system can't do that, it has its name from the start and is removed when it fails or the window closes.
- A forwarded port is a listener on 127.0.0.1 in the worker of `rex.link`
  ([decision 13](decisions/0013-port-forwarding.md)). A side that reads slowly slows down the other one, and terminals
  come before large downloads. When the host's connection is lost, the connections of the port are reset and the
  listener stays.

## The config

The config is TOML or Lua ([decision 14](decisions/0014-config-in-lua.md)). `walk_config` in `rex.config` goes through
the settings of either, so a setting has one name, one limit and one message. `rex.config.apply` adds what was changed
in the app, where the file says nothing ([decision 10](decisions/0010-managed-settings.md)).

- `rex.native.run_lua_config` runs a Lua file from its beginning each time. The functions in `rex` only write down how
  they were called, and that list is the answer. `reload_calls` in `rex.config` makes settings of it.
- `require` opens nothing. When a run needs a file that nobody has read yet, it ends and its answer is the path.
  `rex.app` reads the file and runs everything again. So the tests need no files, and the window knows which ones to
  watch.
- Lua has limits on its steps, time, memory and calls, but nothing can stop a call into C. So the window runs a changed
  config on another thread and keeps the last good one until that is done. The start, `check-config` and `attach` wait
  for it.
- Once a second the UI thread looks whether a config or theme file has changed. A file on a network drive that doesn't
  answer holds up the window.
- Every window is a process of its own, and all write the same `state.toml`. To save, a window takes a lock, reads the
  file again and puts in only what it changed itself.
