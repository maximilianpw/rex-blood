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

- When both files are there, `config.toml` counts, so a new `init.lua` never takes away a config that works. rex-blood
  says that it doesn't read `init.lua`. Try the new one with `rex-blood check-config ~/.config/rex-blood/init.lua`, and
  then delete `config.toml`.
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

- The [settings](config.md#settings) have the same names, values and limits in both files. A list is written
  `{ "one", "two" }`.
- `rex.set` with a table sets what the table names and leaves the rest alone. When a setting is set twice, the later
  call counts, unless there is a mistake in it.
- `rex.unbind` also takes away what this file has bound before it. In `config.toml` a removal never does.
- `rex.host` takes `remote_control = true` as well. Of a list of `endpoints` rex-blood uses the first with `http://` or
  a socket, and no other one when that doesn't answer.
- `require("keys")` runs `keys.lua` beside `init.lua`, or `keys/init.lua`. `require("keys.tabs")` runs `keys/tabs.lua`.
  As in Rex, you can add other directories to `package.path`, such as one with a module that both programs use.
- `rex.log("text")` and `print("text")` write to the terminal that rex-blood was started from.

## What belongs in Rex's own file

rex-blood only writes down what the file asks for. It never calls one of its functions later. So these do nothing here
and give a warning:

- `rex.action`, and a function in place of an action's name in `rex.bind`. Define the action in
  `~/.config/rex/init.lua`. Its key can be here: `rex.bind("alt+s", "scratch")`.
- The settings that Rex itself has, `resume` and all below it.
- `rex.session`, `rex.client`, `rex.ui`, `rex.call` and what else asks a server. There is none while the file is read,
  so they return `nil` and the reason.
- `rex.exec`. A config of rex-blood can't run commands.
- `rex.json`, `rex.profile`, `rex.bindings` and `rex.modes`.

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

- If the file isn't valid Lua or an error stops it half way, nothing in it applies and everything stays as it was. The
  same goes for a file that runs for too long, takes too much memory or makes more than 5,000 calls. rex-blood stops it.
- `check-config` shows warnings as well, but they alone don't make it end with status 1.

## When it is read again

rex-blood runs the file again by itself when it changes, or one that it has loaded with `require`, `dofile` or
`loadfile`. Rex reads its own file again only after `rex config reload`. What the file reads with `io.open` isn't
watched. After a change there, run Reload Config in the command palette.

One reading can run the file several times, so it is no place to write files.

## What its Lua can't do

It is Lua 5.1 with its standard library, as in Rex. `os.execute`, `io.popen` and `os.exit` raise an error, as they do
there. `goto` is missing, and so is what Rex's documentation lists as
[extensions to Lua 5.1](https://www.superlogical.com/rex/docs/reference/lua#extensions-to-lua-51), such as `bit`, `utf8`
and `table.move`.
