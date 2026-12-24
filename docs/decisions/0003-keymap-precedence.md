# 3. Which shortcut wins

**Choice.** From lowest to highest:

1. rex-blood's defaults
2. `init.lua` on the host that has the session
3. `init.lua` on this computer
4. what was changed in the app, on the Shortcuts page of Settings
5. rex-blood's own config

The host puts its keymap on top of our defaults. The result goes to this computer's Rex server as a lower layer, and
that server puts its own config on top. [Which shortcut wins](../shortcuts.md#which-shortcut-wins) has examples.

**Alternatives.** Leave this computer's `init.lua` out for remote sessions. Or ask this computer's server for its keymap
and send that to the host as overrides, which was our first plan.

**Strongest objection.** Removals and `exclusive` don't survive being sent between servers.

**Why.** The official app runs shortcuts and actions from this computer's config even in remote sessions, and that is
what a person expects from their own keyboard. Sending the host's keymap down, instead of ours up, lets removals in the
local config work, because the local server evaluates them itself. `exclusive` is lost on the way, so rex-blood copies
it from the keymap that declared the mode.

Someone who changes a shortcut in the app expects the change to count, wherever the shortcut came from. So layer 4 is
above `init.lua`. It is below the config, because nothing in the app may change what the file sets
([decision 10](0010-managed-settings.md)). The page refuses keys that the file binds or frees, rather than saving a
shortcut that never works.
