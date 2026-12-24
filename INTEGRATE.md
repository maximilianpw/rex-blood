# For the packages around rex.link and rex.desktop

Nothing has to change for the rest to compile. These make use of what is new.

## rex.client: a server that was replaced

`rex.wire.Bootstrap` has a new field, `instance_id: str`, with `""` as its default. It is a random ID for
this run of the server. `rex.link` compares it itself. When it differs, `rex.link` says `HostState.Online`,
then `PaneEvent.Attaching` for every pane of that host, and refuses input to each until it is `Restored`.

`Client.on_online` should keep the last ID of each host. When both the old and the new one are known and they
differ, it should drop what it kept from before: views, wishes, statuses and the panes that stay attached
without being shown. A block with the same ID is then another terminal.

## rex.client and rex.app: taking notifications back

`Desktop.withdraw(key)` works for a notice that waits, one that was just handed to the desktop and one that is
shown. It should be called when the pane of a notice is looked at, stops asking for attention or goes away. A
notice that the desktop doesn't take within ten seconds is dropped, so nothing is left to clean up.

## rex.app: coming to the front after a click

`rex.desktop.Event.Clicked.token` is now there whichever of its two signals the desktop sends first.
`App.on_desktop` in `rex/app/effects.blood` ignores it. Handed to the window as its activation token, it lets
the window come to the front on Wayland.

## docs/architecture.md

In "Connections", replace the lines about silence and about addresses with these:

- A message that began to arrive has to end: within 20 seconds, or 30 for a terminal's first contents.
  Every 16 KiB that come give it all of that time again. Time in which we don't read ourselves doesn't count.
- A request that is `Lost` is never sent later. Unless a pong shows that the server has read it, its
  connection is reset, and what the kernel still held is thrown away. A Unix socket has nothing to throw
  away: what was written is with the server already, which may still read it.
- `session.bootstrap` tells which run of the server answers. Another one than before ends every stream of
  that host, and its panes take no input before they are restored from a new snapshot.
- An address counts as good once a Rex server has said hello there. One that is silent makes way for the next
  one of the same name. Terminals use the address that the host's control connection is on.

And about the desktop bus, which has no section yet:

- A call that isn't answered within 5 seconds is given up, and its late answer isn't taken for another's. A
  notice that isn't shown within 10 seconds never is.
