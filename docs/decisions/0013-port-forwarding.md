# 13. Forwarded ports

**Choice.** A port of a host is carried to this computer over the connection to its Rex server. rex-blood listens
on 127.0.0.1 for it, on the same port if that is free and else on another one, and says which. Links to
`localhost`, `127.0.0.1`, `0.0.0.0`, `[::1]` and `[::]` in a terminal on another host forward their port without
asking and open with the port here. The same worker thread and poller carry the terminals and the forwards. A
forward lasts until it is stopped, its session or its host's connection is closed or the window closes. A
connection that is only lost doesn't end it. The Hosts page of the settings lists them. Nothing is remembered
for the next start.

**Alternatives.** Running `rex forward` or `ssh -L` in the background; one thread for each connection; an address
to listen on in the config; asking before a link forwards; a mark at the host in the sidebar.

**Strongest objection.** A click makes something on this computer listen, and every program and every user here
can then reach that port of the host. Another program on this thread could also slow the terminals down.

**Why.** Rex's own server does all of it, so neither SSH nor the `rex` program has to be there. The person
clicked the link to see what is behind it, and without the forward it opens a page of the wrong computer. 127.0.0.1
keeps the network out, and an address in the config would sooner or later be `0.0.0.0`. The message that says where the
port is comes each time one is made. Threads would need a limit too and more care when a host goes; with bounded
buffers and a limit for each turn, a download at full speed leaves the terminals their time. A mark in the
sidebar would be there all day for something that is looked up twice.

**Clicks that a server reports.** A program that follows the mouse hands a click on a link to its server, which sends
`url_clicked`. That counts as the person's click only once for each press in that very pane, and for 2 seconds. Any other
one asks first with the whole address, at most every 10 seconds, and nothing is forwarded before the answer. Otherwise a
server could open pages and listeners on this computer whenever it liked.
