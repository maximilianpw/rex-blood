# 13. Forwarded ports

**Choice.** A port of a host is carried to this computer over the connection to its Rex server. rex-blood listens on
127.0.0.1 for it, on the same port if that is free. A link to `localhost` in a terminal on another host forwards its
port without asking, and opens with the port here. A forward lasts until it is stopped, its session or its host is
closed or the window closes. Nothing is remembered for the next start.

**Alternatives.** Running `rex forward` or `ssh -L` in the background; one thread for each connection; an address to
listen on in the config; asking before a link forwards; a mark at the host in the sidebar.

**Strongest objection.** A click makes something on this computer listen, and every program and every user here can then
reach that port of the host. The forwards also share a thread with the terminals and could slow them down.

**Why.** Rex's server does its part itself, so neither SSH nor the `rex` program has to be there. The person clicked the
link to see what is behind it, and without the forward it opens a page of the wrong computer. 127.0.0.1 keeps the
network out, and an address in the config would sooner or later be `0.0.0.0`. Threads would need a limit too, and more
care when a host goes. With bounded buffers and a limit for each turn, a download at full speed leaves the terminals
their time. A mark in the sidebar would be there all day for something that is looked up twice.

A program that follows the mouse hands a click to its server, and that says which link it was on. rex-blood believes
this only right after a press in that pane, and asks otherwise. Or a server could open pages and listeners on this
computer whenever it liked.
