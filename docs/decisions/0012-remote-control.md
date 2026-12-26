# 12. Who may run actions in the window

**Choice.** Programs that use this computer's own Rex server may, unless `client.remote_control` is false. Programs on
another host may only when `remote_control = true` stands at that host in `config.toml`. The same line decides
[what that host's `init.lua` may do here](../shortcuts.md#what-another-hosts-config-cant-do).

**Alternatives.** Off for every host, as Rex Rune does and as we first had it; one setting for all hosts; asking each
time.

**Strongest objection.** `rex do` can close panes and type into terminals, and a default that lets it in is one more
thing that a program can use without asking.

**Why.** The socket of this computer's server is open only to the person's own programs, and with it they can already
type into every terminal and close every session. Refusing them here protects nothing and breaks `rex -C LABEL do`
without a word, while Rex for Mac has it on. Another host is different: everyone who can use that server could steer a
window on this computer. An address like `http://localhost:7297` may be anybody's server, so it gets no trust from its
name. Asking each time would let a script on another host cover the window with questions.

Opening a link (`client.url.open`, which `rex open` asks for) is the exception for every host. A server can already
report a click on a link, so it follows [the same rules](../config.md#hosts-in-detail) as that.

The shortcuts and actions of a host's `init.lua` come from someone who can write that file, not from the person at the
keyboard. So the clipboard's text goes to nobody who asks, no address opens and no setting changes. A shortcut on a key
that nobody presses to write may do everything else in the window, because the person sees it happen and can take it
back, and because hosts bind such things for good reasons. An action may not, because it could do it at any time after
the key.
