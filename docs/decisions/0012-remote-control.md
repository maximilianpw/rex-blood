# 12. Who may run actions in the window

**Choice.** Programs that use this computer's own Rex server may, unless `client.remote_control` is false.
Programs on another host may only when `remote_control = true` stands at that host in `config.toml`. "This
computer's own server" is the one the window was started with, and only when it is reached over a socket file.
When a program is refused, the window says so, at most once a minute per host, with what to change.

An action in this computer's config may also call `client.perform` on another host, to show a session there. That
request passes through this window, which remembers it and lets exactly that action in while the call is open.

**Alternatives.** Off for every host, as Rex Rune does and as we first had it; one setting for all hosts;
asking each time.

**Strongest objection.** `rex do` can close panes and type into terminals, and a default that lets it in is one
more thing that a program can use without asking.

**Why.** The socket of this computer's server is open only to the person's own programs, and with it they can
already type into every terminal and close every session. Refusing them here protects nothing and breaks
`rex -C LABEL do` without a word, while Rex for Mac has it on. Another host is different: everyone who can use
that server could steer a window on this computer. An address like `http://localhost:7297` may be anybody's
server, so it gets no trust from its name. Asking each time would let a script on another host cover the window
with questions.

**What a host does without asking.** The same line, `remote_control`, decides what a host's `init.lua` may do here. Its
shortcuts and what its actions leave for the window (`client_actions`) come from someone who can write that file, not from
the person at the keyboard. Without the line they reach that host's sessions only. Three things are never theirs, whatever key they are on: the
clipboard's text goes to nobody who asks (Paste), no address opens and no setting changes. Everything else in the window
is allowed to a shortcut on a deliberate key, because the person sees it happen and can take it back, and because hosts
bind such things for good reasons. It isn't allowed to an action, which could do it at any time after the key.
