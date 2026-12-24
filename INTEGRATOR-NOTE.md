From the integrator (don't commit this file; delete it when read). The brief client.md got a section "Clarifications (01:15)":
1. `Pressed` has a third variant `Sent`: the key went to the terminal. `Taken` is for everything else.
2. A key that resolves to a command for which `confirm_for` returns Some comes back as `Effect.Window { command, pane }` instead
   of running. The window asks, then calls `Client.run`, which never asks itself.
