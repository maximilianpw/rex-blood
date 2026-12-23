# 2. One link service, one worker, and a machine per host

**Choice.** `rex.link.Rex` is the only service for talking to hosts. One worker thread runs all of them. Each
host's behaviour is a sans-I/O state machine.

**Alternatives.** Separate services for control requests, pane streams and events; one thread per host, as
bterm has one worker for its terminals; using `http.WsConn`, which owns its socket.

**Strongest objection.** One service with a command enum hides from the type of a function whether it needs
terminals or only requests (Astra). Both reviewers also warned that decoding a large snapshot on the worker
delays the other hosts.

**Why.** Tickets, resuming and lifetimes tie the control connection to the terminal streams, so splitting
them put protocol order in the hands of callers; the first draft had three races because of it. A machine
without sockets can be driven by a property test, which found two bugs before any real server was involved.
Decoding 5 MB takes about 20 ms, which is well inside the server's limits.
