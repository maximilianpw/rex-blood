# 3. Which shortcut wins

**Choice.** From lowest to highest:

1. rex-blood's defaults
2. `init.lua` on the host that has the session
3. `init.lua` on this computer
4. what was changed in the app, on the Shortcuts page of Settings
5. rex-blood's own config

The host resolves its own keymap with our defaults under it. The result goes to this computer's Rex server as
a lower layer, and that server puts its real config on top. For sessions on this computer, layers 2 and 3 are
one. Without a local Rex server, each host uses its own keymap.

**Alternatives.** Leave this computer's `init.lua` out for remote sessions, which both reviewers asked for.
Or ask this computer's server for its keymap and send that to the host as overrides, which was our first plan.

**Strongest objection.** Removals and `exclusive` don't survive being sent between servers (Neon, Astra).

**Why.** The official app runs shortcuts and actions from this computer's config even in remote sessions, and
that is what a person expects from their own keyboard. Sending the host's keymap down, instead of ours up,
lets removals in the local config work, because the local server evaluates them itself. `exclusive` is lost on
the way, so rex-blood copies it from the keymap that declared the mode. A key layer can't say it either, so rex-blood
puts in what its own config says of a mode. That counts first, then this computer's Rex config, then the host's. Two
cases can't be told apart from a mode that this computer's Rex config doesn't have: it declares one and binds a single
key there that rex-blood's config frees, or it only declares one and rex-blood's config binds a key there. Then the
mode is exclusive when either of the two says so. `[[shortcuts.modes]]` settles it. A Lua function on this computer
can't run for a remote pane, because `client.key` reaches only the pane's own server; the key then goes to the pane.

**Changes made in the app.** Layer 4 is made from `[[shortcuts.changed]]` in `state.toml`. Each entry says which
action it is about, the keys it had and the keys it has now. The layer takes the old keys from that action and
binds the new ones. It is above `init.lua`, because someone who changes a shortcut in the app expects the change
to count, wherever the shortcut came from. It is below the config, because nothing in the app may change what the
file sets ([0010](0010-managed-settings.md)). So the page refuses keys that the file binds or frees, rather than
saving a shortcut that never works. An entry keeps the old keys so that one change can be taken back without
touching the others.

**Whose word counts.** A server answers with whatever it likes, so rex-blood puts layers 4 and 5 on top of each answer
again, by what they say and not by the source that the answer names. What a host that isn't trusted may bind is in
[decision 12](0012-remote-control.md).

**The last request.** By its documentation a server goes by the last `client.keymap` of a connection when a key reaches a
block. So this computer's server must not be left with another host's shortcuts. It works on several requests at once:
in 150 tries of 150, a big request was the one it kept although a small one was sent right behind it (Rex 1.0.1), and two
of the same size can cross too (also in 1.1.0-preview.4). So when two requests to a server were under way at a time, or one had
another host's shortcuts, rex-blood sends its own once more, alone, after all of them are answered. For the time in between, the
actions of blocks that such a request binds go under names that no server knows, and get their own back in the answer.
