# The config in Lua

`~/.config/rex-blood/init.lua` can take the place of `config.toml`. It has the functions of
[Rex's own `init.lua`](https://www.superlogical.com/rex/docs/customize/config) and can say all that `config.toml` can:

```lua
rex.set("font.size", 13)
rex.set("appearance", { mode = "dark", dark_theme = "nord" })

rex.host{ label = "Build machine", endpoint = "http://build.example:7297" }

rex.unbind("ctrl+k")
for i = 1, 9 do
  rex.bind("ctrl+b>" .. i, "client.tab.goto", { index = i })
end
```

- When both files are there, `config.toml` counts. rex-blood then says that it doesn't read `init.lua` until
  `config.toml` is gone, so a new `init.lua` never takes away a config that works. Try the new one with
  `rex-blood check-config ~/.config/rex-blood/init.lua` before you delete the old one.
- `--config FILE` and `check-config FILE` take that file alone, as Lua when its name ends in `.lua`.
- Rex's `init.lua` is another file, in `~/.config/rex`, and the Rex server runs it. rex-blood uses the hosts, shortcuts,
  modes and actions in there anyway. You don't have to repeat them.

## What to write

| In `init.lua` | In `config.toml` |
|---|---|
| `rex.set("font.size", 13)` | `font.size = 13` |
| `rex.set("font", { size = 13, weight = 400 })` | `[font]` with `size` and `weight` |
| `rex.set{ font = { size = 13 }, sidebar = { open = false } }` | `[font]` and `[sidebar]` |
| `rex.host{ label = "Shed", endpoint = "http://shed.example:7297" }` | `[[hosts]]` with `name` and `address` |
| `rex.bind("alt+t", "client.tab.new")` | `[[shortcuts.bindings]]` with `keys` and `action` |
| `rex.bind("ctrl+b>d", "pane.split", { direction = "down" })` | the same with `args` |
| `rex.bind("resize/h", "pane.resize", { direction = "left" })` | the same with `mode = "resize"` |
| `rex.bind("alt+g", "client.find.next", nil, { when = "searching" })` | the same with `when` |
| `rex.unbind("ctrl+k")` | `[[shortcuts.removals]]` with `keys` |
| `rex.unbind("ctrl+tab", "client.tab.next_global")` | the same with `action` |
| `rex.unbind{ mode = "resize" }` | the same with `mode` alone |
| `rex.mode("resize", { exclusive = true })` | `[[shortcuts.modes]]` |

- The names of the [settings](config.md#settings), their values and their limits are the same in both files. A list is
  written `{ "one", "two" }`.
- `rex.set` with a table sets what the table names and leaves the rest alone. When a setting is set twice, the later
  call counts, unless there is a mistake in it. Whether there is a theme of that name shows only at the end, so a name
  that nobody has leaves the theme as it was before the file ran.
- `rex.unbind` also takes away what this file has bound before it. In `config.toml` a removal never does.
- `rex.host` takes `remote_control = true` as well. Of a list of `endpoints` rex-blood uses the first with `http://` or
  a socket, and no other one when that doesn't answer.
- `require("keys")` runs `keys.lua` beside `init.lua`, or `keys/init.lua`. `require("keys.tabs")` runs `keys/tabs.lua`.
  As in Rex, you can add other directories to `package.path`, such as one with a module that both programs use.
- `rex.log("text")` and `print("text")` write to the terminal that rex-blood was started from.

## What belongs in Rex's `init.lua`

rex-blood only writes down what the file asks for. It never calls one of its functions later. So these do nothing here
and give a warning:

- `rex.action`, and a function in place of an action's name in `rex.bind`. Define the action in
  `~/.config/rex/init.lua`. Its key can be here: `rex.bind("alt+s", "scratch")`.
- The settings that Rex itself has, `resume` and all below it.
- `rex.session`, `rex.client`, `rex.ui`, `rex.call` and what else asks a server. There is none while the file is read,
  so they return `nil` and the reason.
- `rex.exec`, which Rex allows while it reads its own file. A config of rex-blood can't run commands.

`rex.on` works in neither file, only in scripts for `rex do`.

`rex.bind`, `rex.unbind`, `rex.mode` and `rex.host` are written the same in both files, so you can copy most of them.
These are the exceptions:

- rex-blood can't use a host with an `ssh://` or `https://` address.
- It doesn't know the keys of the number pad, Caps Lock and the keys that only some keyboards have, such as `[IntlRo]`.
- The modifiers come before the key, and each only once. Rex takes `a+ctrl` too.
- Rex refuses some keys that rex-blood takes, such as `ctrl+?`, `alt+ö` and `[PrintScreen]`.
- Rex leaves out a host that has `remote_control`. It doesn't know `when` either, so such a shortcut always works there.

`rex.set` can't be copied, because the settings are different ones. For a file that both programs run, `rex.blood` is
true in rex-blood and `nil` in Rex:

```lua
if not rex.blood then
  rex.action{ name = "scratch", title = "Scratch", run = function() end }
end
```

## Mistakes in it

A call with a mistake is left out, and the rest of the file applies. In a table for `rex.set` only the setting with the
mistake is left out. What counts instead is [the same as in `config.toml`](config.md#when-something-is-wrong). rex-blood
names the file and the line of the call:

```
init.lua:3: font.size: Use a number from 8 to 48.
keys.lua:12: rex.bind key: "hyper+x" can't be used, because "hyper" isn't a modifier.
init.lua:20: warning: rex.action: rex-blood can't run an action. Define “scratch” in Rex's own init.lua, and it works here too.
```

- If the file isn't valid Lua or an error stops it half way, nothing in it applies and everything stays as it was.
- The file is stopped after 50 million steps of Lua or 3 seconds of work, with 128 MiB of memory in use, or after 5,000
  calls of these functions. That is such an error too.
- Lua forgets where a call right after `return` was, as in `return rex.set("font.size", 99)`. Such a mistake has the
  line of what came before it, or none.
- `check-config` shows warnings as well, but they alone don't make it end with status 1.

## When it is read again

rex-blood runs the file again by itself when it changes, or one that it has loaded with `require`, `dofile` or
`loadfile`. Rex reads its own file again only after `rex config reload`. What the file reads with `io.open` isn't
watched. After a change there, run Reload Config in the command palette.

One reading can run the file several times, because it starts anew with each file that it loads. So it is no place to
write files.

The file runs beside the window, which goes on with the last config until it is done. Something that waits, such as
reading a named pipe, can't be stopped. Then the last config stays, and rex-blood says so after a few seconds. When
rex-blood starts, the window opens only after the file has run.

Once a second the window itself looks whether one of these files has changed. If one is on a network drive that has
stopped answering, the window stands still until the drive answers. So keep what the config loads on this computer.

## How its Lua differs from Rex's

It is Lua 5.1 with its standard library, as in Rex. `os.execute`, `io.popen` and `os.exit` raise an error, and compiled
Lua and libraries written in C can't be loaded, as it is there. These are different:

- `goto` is missing, and so is what Rex's documentation lists as
  [extensions to Lua 5.1](https://www.superlogical.com/rex/docs/reference/lua#extensions-to-lua-51), such as `bit`,
  `utf8` and `table.move`. Rex 1.0.1 doesn't have those extensions yet either.
- `string.format("%s", x)` takes only a text or a number. Write `tostring(x)` for anything else.
- `rex.unbind` returns nothing. In Rex it returns how many shortcuts it has taken away.
- `rex.json` and `rex.profile` only give a warning. So do `rex.bindings()` and `rex.modes()`, which return an empty
  list.
- `debug` has only `getinfo` and `traceback`, `os.setlocale` raises an error, and `io.read` finds nothing to read.
