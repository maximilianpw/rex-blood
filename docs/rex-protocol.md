# What a Rex server does

Rex documents [the methods of its API](https://www.superlogical.com/rex/docs/reference/api), and
`rex api describe METHOD` prints them as the server at hand has them. This page has what neither says and what is easy
to get wrong. The messages themselves are in `rex/wire`.

Unless a line says otherwise, it was tried with a server of Rex 1.0.1. That one speaks API 31, which rex-blood asks for
from every server. The documentation online is about the newest server, so it also has things that 1.0.1 lacks.
[A test server](development.md#try-a-change) is the place to try something yourself.

Rex calls a tab a window and a pane a block.

## Connecting

- `session.bootstrap` attaches the client to one session at most. For any other, `data.connect` and `session.own_block`
  fail without `session.attach`. A `session.own_block` sent right behind it, before its answer, was refused too.
- The first message (`hello`) may be 1 MiB long, as any other. The limit of 512 bytes in `rex/wire/frame.blood` is our
  own.
- A login server that turns a caller away answers the HTTP request with status 403 and JSON, whose `error` says why.
- `server.config_reload` works only over the server's socket file.
- `XDG_RUNTIME_DIR` alone doesn't move a server's files out of `/run/user/UID/rex`. `REX_RUNTIME_DIR` does.

## Order

A server works on several requests of a connection at once. By the documentation only `client.key`, `client.action`,
`block.event` and what changes the focus or the layout run in the order they were sent. So:

- `com.superlogical.terminal.write` can overtake a paste or fall behind it. A write and then a paste came out wrong in
  15 of 20 tries, and in 6 of 20 with 1.1.0-preview.4. rex-blood types with `client.key` and `block.event` instead.
- By the documentation the last `client.keymap` of a connection counts. In fact it is the one that the server finishes
  last. A big request won over a small one sent right behind it in all of 100 tries. Of two equal ones the first won in
  most. 1.1.0-preview.4 is the same. What rex-blood does about it is in
  [the architecture](architecture.md#shortcuts-and-actions).
- What a client sends right before it hangs up can be lost. Of 20 blocks that were closed like that 12 were still there.
  `session.disown_block` was lost too. So wait for the answer first.

## Keys and shortcuts

- `client.key` reaches only the server that has the pane. So a Lua function in this computer's `init.lua` can't run for
  a pane on another host.
- By the documentation a Lua function on a key may run for 5 seconds. The keys behind it wait that long.
- A layer in `client.keymap` can't say that a mode is `exclusive`. An answer has the shortcuts that are left after all
  removals, but not the removals. So neither gets from one server to another.
- The problems in an answer have no codes. rex-blood tells them apart by their text: `mode "x" is not defined`,
  `unknown action …`, `… is declared but nothing is bound in it`, `nothing is bound to …` and `"…" is not bound to "…"`.
  Another version may word them in another way.
- A server says nothing about an unknown action in a layer of `defaults`, or about two shortcuts there that get in each
  other's way.
- A client gets the keymap and the actions of a server, but none of its settings.

## Mouse, clipboard and folders

- A `wheel` event moves by one line, also when its `delta_y` is 3. Three lines are three events.
- A click with Shift alone reaches no program, because the server leaves it for selecting text. One with Shift and Ctrl
  does.
- A server answers what a program asks its terminal, except for the clipboard (OSC 52 with `?`). That question is in the
  output, and the client has to answer it.
- The `cwd` of a new terminal knows no `~`. A folder that isn't there becomes the home folder without an error, so `~`
  seems to work and `~/src` doesn't.

## Who owns a terminal

- Anyone who is attached can resize a terminal that nobody owns. When somebody else owns it, a resize is answered as if
  it had worked, and changes nothing.
- An empty list of blocks means every block of the session, for `session.own_block` and `session.disown_block`.

## Closing and undo

- 1.0.1 knows only `undoable: true`, and keeps things for about a minute. `undoable_for_secs` came with API 33.
- Only the client that closed something can undo it. It can still do that after a lost connection, if it comes back with
  its `reconnect_token`.
- A session without a tab is gone for good when it is closed, whatever the request says.

## Output and sockets

- `com.superlogical.terminal.format` gives the text of a terminal in place of a stream. Output that comes meanwhile can
  be in both. Lines of double width or height (`ESC # 6`) come back as normal ones.
- When the socket of a stream is lost, the server keeps the stream for 60 seconds. The greeting has the time.
- The sockets of terminals, files and ports close with one of these codes:

| Code | Meaning |
| --- | --- |
| 1000 | All is done |
| 1001 | The other end of a forwarded port isn't there or broke off. With `keepalive` in the reason, the connection was silent for too long |
| 1008 | The ticket was refused |
| 1009 | A message was longer than 65,536 bytes |
| 4000 | The block was closed |
| 4006 | The client broke a rule, such as sending more or fewer bytes of a file than it said |

## Files

- An upload ends with an empty message. Without it the server waits.
- A terminal takes 100 MiB a file, and has at most 16 uploads that have begun or have a ticket.
- The server types the paths of a `batch` together when its last file is there. If one is missing, it types nothing.
- A download can't be a folder. The server knows `~` and paths relative to the program in the foreground. It doesn't
  know `file://` or a line number, as in `notes.txt:12`.

## Forwarded ports

rex-blood does it as `rex forward` does, with a flavour of block that isn't in the documentation.

- `session.new_block` with the flavour `com.superlogical.tunnel.dial` and the options `host`, `port` and
  `client_address` makes one. `session.list_blocks` and `rex forward ls` show it, but no view does.
- Each connection is a `data.connect` with a new name in `data_ref_id` (`conn:NAME`) and the subprotocol
  `rex.data.bytes.v1`. Every message is bytes of the connection. An empty one ends its direction.
- Another client than the owner gets a ticket too, but its socket closes with 4006.
- The block outlasts its owner, as one that nobody owns. A client that comes back with its `reconnect_token` owns it
  again. Otherwise somebody has to close it.
- When the client closes the socket, the server drops what a slow program on the host hasn't read yet. This was seen in
  use and not measured.
- An `idempotency_key` gives the same block again for some minutes: also to another client, for another session, and
  after the block was closed.
- `com.superlogical.terminal.ports` lists the ports of one terminal only.
