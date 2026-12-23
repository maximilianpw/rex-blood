# 3. Which shortcut wins

**Choice.** From lowest to highest:

1. rex-blood's defaults
2. `init.lua` on the host that has the session
3. `init.lua` on this computer
4. rex-blood's own config

The host resolves its own keymap with our defaults under it. The result goes to this computer's Rex server as
a lower layer, and that server puts its real config on top. For sessions on this computer, layers 2 and 3 are
one. Without a local Rex server, each host uses its own keymap.

**Alternatives.** Leave this computer's `init.lua` out for remote sessions, which both reviewers asked for.
Or ask this computer's server for its keymap and send that to the host as overrides, which was our first plan.

**Strongest objection.** Removals and `exclusive` don't survive being sent between servers (Neon, Astra).

**Why.** The official app runs shortcuts and actions from this computer's config even in remote sessions, and
that is what a person expects from their own keyboard. Sending the host's keymap down, instead of ours up,
lets removals in the local config work, because the local server evaluates them itself. `exclusive` is lost on
the way, so rex-blood copies it from the keymap that declared the mode. A Lua function on this computer can't
run for a remote pane, because `client.key` reaches only the pane's own server; the key then goes to the pane.
