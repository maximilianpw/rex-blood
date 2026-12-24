# 14. A config in Lua

**Choice.** `~/.config/rex-blood/init.lua` can take the place of `config.toml`. It calls the functions of Rex's own
`init.lua`, and the settings have the names from `config.toml`. The program links Lua 5.1.5 and runs the file itself. The
functions only write down their calls, and the code that reads TOML reads those too. A function bound to a key, `rex.action`
and the like give a warning that points to Rex's `init.lua`, where the server can run them. When both files are there,
`config.toml` counts and `init.lua` is reported as a mistake. The start waits for the file. A reload runs it on a thread of
its own.

**Alternatives.** TOML alone; settings of ours in Rex's own config, asked for through its server; Lua that only makes a TOML
file; LuaJIT; a helper process that runs the file; `init.lua` before `config.toml`.

**Strongest objection.** Limits on steps and memory can't stop a call into C that waits or takes long, such as reading a pipe. A
process of its own could be killed. Astra asked for one, and so did Neon in its second answer. There is no second one from
Astra, because its quota was used up.

**Why.** People who use Rex already write their shortcuts and hosts in Lua, and TOML has no loops, conditions or modules. Rex
ignores settings that it doesn't know, and its server gives a client the keymap and the actions but no settings. Making TOML
from Lua would lose the line of each call and which of two came later.

Rex's Lua is 5.1 too. The file runs for a few milliseconds, so LuaJIT would gain nothing, and its compiler gets in the way of
the hook that stops an endless loop. Lua 5.1 gets no more releases. It is small, and the file is the person's own.

A thread keeps the window alive as a process would, and the last config stays in force. What it can't do is end a file that
waits for ever, so that thread is left behind until the window closes. A process would need limits, a way to find its own
program and one more protocol for a mistake that hardly anybody makes. Rex's server runs its own file inside itself, too.
Only the run has a thread of its own. The window itself looks every second whether a file has changed, as it does with
`config.toml`, so a file on a network drive that has stopped answering holds it up.

The window reads the config again by itself. If `init.lua` counted first, the first save of a new one would take away the
hosts and shortcuts of a `config.toml` that works.

**Left out so far.** `rex.json`, the lists of `rex.bindings` and `rex.modes`, the functions that Rex adds to Lua 5.1, and
trying the other `endpoints` of a host when the first doesn't answer. All of them can come later without breaking a config.
