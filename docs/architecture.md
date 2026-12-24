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
| `rex.config` | Settings, the state file, the Rex Rune importer: text in, values out | nothing |
| `rex.keys` | Chords, commands, the keymap table and its matcher | nothing |
| `rex.model` | Pane rectangles, focus and divider geometry, agent status roll-up, titles | nothing |
| `rex.look` | Themes, the palette derived from one, sizes | nothing |
| `rex.native` | libghostty-vt behind the `Snapshots` service. The only package that calls C | libghostty-vt |
| `rex.link` | Connections to hosts behind the `Rex` service | sockets |
| `rex.client` | Everything the app knows and decides without a window: hosts, sessions, tabs, what is attached, owned and sized, commands, shortcuts, status, notifications | servers, through `rex.link` only |
| `rex.app` | `main`, the window, drawing, files, the desktop | window, files, D-Bus |

## Threads

- The UI thread owns all application state and never waits for a socket.
- One worker thread runs every host's connections with one poller (`rex.link.work`). Connecting never
  blocks it.
- Looking up a host name blocks and decoding a big snapshot takes long, so `rex.link.help` does both, on as
  many threads as the program forks. They share one queue, and names never take the last one. A look-up
  can't be interrupted: when `Bridge.is_busy()` after `has_left()`, the program exits without joining.
- `Rex.send` puts an order on a shared desk and wakes the worker. The worker puts events there and rings
  the `Doorbell` once, until the UI drains them.
- A pane with 2 MiB of contents and output that wasn't drained, or that waits for its snapshot to be
  decoded, isn't read until that is used up. Only that pane waits.
- `fork` can run its work on the calling thread when no other can be had. `work` and `help` notice that and
  return at once.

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
  configuration file, which can wait for a person.
- Answers for an earlier try at a pane or an earlier opening of a host are ignored.
- A server or a single terminal's socket that goes silent is given up after 20 seconds, unless we have
  stopped reading it ourselves.
- An address that doesn't answer makes way for the next one of the same name.

## A pane, from the server to the screen

Ticket, terminal socket, Ghostty snapshot, `Snapshots.decode`, VT into Blood's `vt`, then the live stream.
Rex's own messages in the stream carry a nonce, so a program can't forge them; `rex.wire.TerminalStream`
takes them out and turns them into events at the exact byte where they apply. The size in them is the only
thing that changes a pane's grid.

A snapshot this build can't read is replaced by `com.superlogical.terminal.format`, which can repeat
output that arrives while attaching. The pane is marked as inexact. At most 64 MiB of VT are restored. Above
that, scrollback is left out and the pane is inexact too.

The server's terminal has already answered every query a program made, so whatever Blood's `vt` wants to
reply is dropped.

## What is on show

`rex.client.Client` is the application without its window. The window tells it what a person did and what
`rex.link` heard, and does what comes back as `Effect`s: draw again, restore a terminal, notify, copy, ask.
Its tests run it against a small Rex server that lives in the tests.

Each session has two views: the server's, and that one with every wish still on its way put in. A wish is a
change whose result is certain enough to show at once: another tab or focus, zoom, a split's ratio, a floating
pane's place, bringing one back. It goes away when the server refuses it, when a view with its revision comes,
or after 8 seconds. New, closed and moved panes appear when the server has them.

After every event `settle` compares what is shown with what was asked for: it attaches to the session, opens
the terminals of the tab, claims and sizes them, and marks their status as seen. The 24 terminals shown last
stay attached, so going back to one is instant.

After a reconnect the old views stay until the new ones are there, and everything a server told before counts
for nothing.

## Input

Every key goes to the server as `client.key` with the pane it is meant for, or runs a command of ours when
the keymap says so. The server runs a Lua function bound to the key, or hands the key to the program: that
is how Ctrl+H/J/K/L reach Neovim and fzf. Paste, mouse and wheel go through `block.event`. All of these are
handled in the order they were sent; `terminal.write` is not, so it isn't used.

Input goes through `Command.Input`, which the connection itself refuses while the host isn't online or the
pane isn't live and restored. It isn't kept for later, with one exception. Who presses a shortcut for a new
pane and types on means the new pane. From the request until its terminal is open, at most 3 seconds and 64
keys, `rex.client` keeps what is typed for it. It is dropped when the server refuses, when that takes longer,
or when the person turns to another pane.

## Size and ownership

A terminal has the size its owner gives it. When the window gets the focus or shows another tab, it claims
the panes on screen, once. A key, click or paste claims the pane it goes to. Scrolling, selecting and
hovering claim nothing, and neither does losing a pane to another client, or two clients would fight over
it. A pane on screen that nobody owns is claimed while the window has the focus. Only an owner sends a size,
at most 25 a second while the window is dragged. Anyone else draws the grid as it is.

## Keymap

See [decision 3](decisions/0003-keymap-precedence.md). Every host has its own keymap, asked for when it
connects and whenever a server says its config changed. Until it is there, and when a server says nothing for
8 seconds, rex-blood's own shortcuts work alone.

A server knows no shortcuts that work only while Find is open, but it says which layer each one came from. So
those from `config.toml` are in a layer of their own, `rex.keys.SEARCH_LAYER`.

## Actions, status and notifications

- An action of `init.lua` runs on this computer's server when its config has it, wherever the session is, and
  otherwise on the session's host. Only this computer's server may reach other hosts through the window.
- Other programs may run actions in the window (`rex -C LABEL do ACTION`) only with `client.remote_control`.
- The status of a program comes from events. What happened before a connection is read once per terminal, the
  session on show first, at most 3 reads at a time per host.
- A pane notifies only while the person isn't looking at it: at most once in 2 seconds with the newest text,
  and 8 times a minute per host. The rest is summed up in one notification.
- Only the focused pane of the focused window may set the clipboard.

## Config and state

`$XDG_CONFIG_HOME/rex-blood/config.toml` belongs to the person and is only read, so it can be a link into
the Nix store. `$XDG_STATE_HOME/rex-blood/state.toml` is the app's own. See [config.md](config.md).

Every window has its own process, and all of them write the same `state.toml`. To save, a window locks
`state.toml.lock`, reads the file again, puts in what it changed since it last read or saved, and replaces the
file whole. The system lets go of the lock when a process dies. A window waits at most 200 ms for it. After
that it says that the change isn't saved yet and tries again with the next one.
