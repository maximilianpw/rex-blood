# Reading the code

This page is for somebody who can program and hasn't seen Blood before. [architecture.md](architecture.md) says how the
parts work together, and [development.md](development.md) how to build, try and test a change.

## Where to begin

Read the packages in this order. All but the last use only those before them, and three that can wait until you meet
them: `rex/look` (colours and sizes), `rex/config` (settings) and `rex/native` (calls into C).

| Package | Begin with | What you know then |
|---|---|---|
| `rex/wire` | `tabs.blood`, `view.blood`, `event.blood` | How a server is asked, what a session looks like, what a server reports by itself |
| `rex/model` | `layout.blood`, `status.blood` | Where the panes of a tab go, and what its programs say about themselves |
| `rex/keys` | `command.blood`, `matcher.blood` | Everything a shortcut can do, and how a key press becomes one of these |
| `rex/link` | `service.blood`, `machine.blood`, `pane.blood`, `worker.blood` | How connections are kept. `service.blood` is all that `rex/client` sees of it |
| `rex/client` | `client.blood`, `sessions.blood`, `panes.blood`, `commands.blood` | What the program knows and decides |
| `rex/screen` | `screen.blood`, `view.blood` | One terminal |
| `rex/chrome` | `scene.blood`, `intent.blood`, `draw.blood` | What is drawn around the terminals, and what a click on it means |
| `rex/panels` | `panels.blood`, `picker.blood`, `requests.blood` | The palette, lists, menus, settings and questions |
| `rex/app` | `main.blood`, `window/run.blood`, `window/window.blood`, `app.blood`, `effects.blood` | How all of it is connected |

`package.blood` in each folder says in a sentence what the package is for. The names of the tests are sentences too. To
learn what the program does, read those of `rex/client`.

A host has sessions, a session has tabs, and a tab has panes. What comes from the server keeps
[Rex's own words](rex-protocol.md): a tab is a `window` there, and a pane a `block`. The panes of a tab are in layers.
The first layer has the tiled panes, and each other one floats above them.

`blood show rex.client.Client.settle` prints a function or a type, whatever file it is in, and
`blood map --sig rex/client/panes.blood` lists what is in a file. Both need
[the shell of `nix develop`](development.md#work-on-the-code).

Skip at first what has `lua` in its name, `rex/transfer` (files on their way), `rex/desktop` (D-Bus), `rex/attach` (one
terminal without a window), `rune/` in `rex/config` (the import from Rex Rune), `pictures.blood` and
`picture_records.blood` in `rex/native` (pictures in terminals), `combined_keymaps.blood` in `rex/client` (shortcuts
from more than one computer), and forwarded ports: `tunnels.blood`, `relay.blood` and `forwarded_connection.blood` in
`rex/link`.

## One key to the program

1. `run_loop` in `rex/app/window/run.blood` goes round for as long as the window is open. `Window.handle_events`
   (`window.blood` beside it) hands the key to `App.on_window_event` and `App.on_key` (`rex/app/input.blood`).
2. An open panel, the filter of the sidebar and copy mode get the key first. Otherwise it goes to `Client.press`
   (`rex/client/input.blood`), which asks `Matcher.press` (`rex/keys/matcher.blood`) what the key means now.
   `.Perform` is an action, `.Forward` is for the terminal.
3. `Client.forward` puts the key into a request, `rex.wire.ask.client_key`, and gives it to `rex.link.Rex.send`.
4. `Rex.Live` (`rex/link/bridge.blood`) puts it into a mailbox and wakes the worker thread. There
   `Worker.take_order` (`worker.blood`) and `Host.command` (`host.blood`) hand it to `Machine.command`
   (`machine.blood`), which refuses it if the terminal isn't live.
5. `Host.flush` writes it to the socket. The server gives the key to the program.

## One byte of output to a pixel

1. `Host.on_ready` (`rex/link/host.blood`) reads the socket of the terminal. The bytes go through `Machine.on_bytes`
   (`machine.blood`) and `Machine.on_pane_bytes` (`pane.blood`) to `Machine.on_stream` (`pane_contents.blood`).
2. `TerminalStream.push` (`rex/wire/terminal_stream.blood`) takes out the server's own messages. The rest is an event,
   `.Output`.
3. `hand_events` (`rex/link/worker.blood`) puts it into the mailbox and rings a `Doorbell`, which wakes the window.
4. `run_loop` takes it out. `App.on_link` (`rex/app/effects.blood`) hands it to the client, and `Client.on_pane`
   (`rex/client/panes.blood`) gives it back as an `Effect`. `App.on_pane_event` calls `Screen.feed`
   (`rex/screen/screen.blood`), where Blood's package `vt` changes the cells.
5. `Window.present` sees a `Screen` that `is_dirty` and draws a frame: `rex.chrome.draw` (`rex/chrome/draw.blood`)
   draws what is around the terminals and calls `Screen.view` (`rex/screen/view.blood`) for each of them.

## One new tab

1. The shortcut is `.Perform` with the command `.NewTab`. A click on the button is an `Intent`, which `App.on_intents`
   (`rex/app/intents.blood`) turns into the same command. Both end in `Client.perform` (`rex/client/commands.blood`).
2. `Client.new_tab` (`creating.blood`) asks the server. What is typed from now on waits for the new pane
   (`typed_ahead.blood`).
3. The server says that the session has changed. `Client.on_session_event` (`sessions.blood`) asks for the new view, and
   `Client.on_answer` (`calls.blood`) gets it.
4. `Client.settle` (`client.blood`) compares what is on show with what is open. `Client.keep_panes` (`panes.blood`) sees
   a pane without a terminal and sends `Command.Attach`.
5. `Machine.attach` (`rex/link/pane.blood`) opens a socket for it. What the terminal shows already comes first. A helper
   thread decodes it (`jobs.blood`), and it arrives in `App.on_pane_event` as `.Restored`. That makes the `Screen`.
6. `App.update_picture` (`rex/app/picture.blood`) makes a new `Scene`, now with the tab in it.

## What is unusual in Blood

`blood guide language` explains the language on one page, and `blood guide list` names the other pages. This much you
need first.

There are no imports. A name without dots is from the same package, and any other is written in full, as in
`rex.wire.Event`. What `let` names can change later.

A function says in its signature what it may touch. `needs` lists services, and a service is a set of functions like an
interface. `provide` says which implementation, a `layer`, counts in the block after it. A test provides another one, so
it needs no socket:

```blood
pub fn Client.new_session(mut c: Client, host: rex.link.HostId, label: Option<str>, now: u64) needs { rex.link.Rex } {

provide { rex.link.Rex.Live(links) } { run_loop(…) }    // the program
provide { rex.link.Rex.Memory() } { … }                 // a test
```

That function is a method, called as `c.new_session(host, label, now)`. It can only read a plain parameter, and change
one with `mut`. With `move` it takes a value over, and the caller can't use that any more. The call repeats both words,
except for the value before the dot: `app.on_link(move event, now)`.

A case of an enum can carry values. Where the type is known, its name alone is enough: `.Online`. `match` has to name
every case or end with `_`. `is` tests for one case and takes its values out. There is no null: what can be missing is
an `Option`, so `.Some(x)` or `.None`. A function that can fail says so with `fails`. `?` passes an error or a `.None`
on to the caller, `??` takes another value instead, and `catch` deals with an error:

```blood
let .Some(p) = c.pane_at(pane) else { return .None }
if c.awaiting is .Some(awaited) && awaited.host == id { c.awaiting = .None }
let names = try { rex.wire.read_sessions(answer)? } catch { rex.wire.Malformed { .. } => return }
```

In `rex/client`, `i` is the place of a host in `c.hosts`, `j` that of a session, `k` that of a tab, and `p` that of a
pane in `c.panes`. `now` is a time in nanoseconds. Callers pass it in, so a test can choose it.

## Where a change starts

- How a tab looks: `rex/chrome/tabs.blood` for tabs on top, `sidebar_rows.blood` for those in the sidebar. Colours are
  in `rex/look/palette.blood` and sizes in `metrics.blood`. What a tab says comes from `rex/client/rows.blood` and
  `rex/app/sidebar.blood`.
- A new action: a case of `Command` (`rex/keys/command.blood`), and a row in `rex/keys/catalogue.blood`, which also puts
  it into the palette. Then `blood check rex` names each `match` that has to know it, except those that end with `_`.
  What it does goes into one of these, and nothing complains when you forget that:
  - `Client.perform` (`rex/client/commands.blood`) when the client can do it alone. All others are handed over there.
  - `panel_for` (`rex/panels/panels.blood`) when it opens a panel.
  - `Screen.run` (`rex/screen/screen.blood`) when one terminal can do it alone.
  - `App.run_window_command` (`rex/app/commands.blood`) for the rest.

  Unless you say otherwise, `is_about_focus` (`rex/client/typed_ahead.blood`) takes it for an action on the focused
  pane, and `icon_of` (`rex/panels/palette.blood`) gives it no icon.
- A new default shortcut: `rex/keys/defaults.blood`, and the same place in the table of
  [shortcuts.md](shortcuts.md#rex-bloods-own-shortcuts).
- A new setting: [Change the config](development.md#change-the-config).
- Another request to the server: a function in `rex/wire`, and a `Purpose` in `rex/client/calls.blood`, which says what
  the answer is for. [rex-protocol.md](rex-protocol.md) says how the server behaves.
- The terminal emulation or the window library: [Change Blood's packages](development.md#change-bloods-packages).
- One feature less: [Take a feature out](development.md#take-a-feature-out).
