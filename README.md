# rex-blood

A desktop client for [Rex](https://www.superlogical.com/rex), the terminal multiplexer, on Linux. It is written in
[Blood](https://github.com/anomalyco/blood).

**This is an unofficial project.** It is not made, checked or supported by Superlogical, who make Rex and its official apps.

rex-blood shows the hosts, sessions, tabs and panes of your Rex servers in a native window. The servers keep
everything: closing rex-blood detaches, and all programs run on.

![Three panes with an editor, a test run and a server. In the sidebar an agent on another host needs input.](docs/pictures/dark.png)

It is young, and so is the language it is written in. Expect rough edges, and see [what is missing](#compared-with-the-official-client).

## Install

You need x86-64 Linux with Wayland or X11, a Vulkan driver, a CPU with AVX2, and a server of Rex 1.0.1 or
later. It was mostly tried in Hyprland and Sway, and only briefly on X11. The package brings the fonts it uses by default.

Try it with Nix:

```sh
nix run git+https://tangled.org/maximilian.pw/rex-blood
```

The first build compiles Blood's packages and takes a few minutes.

With Home Manager, add the flake as an input and import its module:

```nix
{
  inputs.rex-blood.url = "git+https://tangled.org/maximilian.pw/rex-blood";
}
```

```nix
{
  imports = [ inputs.rex-blood.homeModules.default ];
  programs.rex-blood = {
    enable = true;
    settings.appearance.mode = "system";
  };
}
```

[docs/nix.md](docs/nix.md) has more examples. The same repository is on [GitHub](https://github.com/maximilianpw/rex-blood) as a mirror.

## Use

```sh
rex-blood                                 # this computer's Rex server
rex-blood --server http://desk:7297       # another one
rex-blood attach                          # one terminal of a session, in the terminal you are in. Ctrl+] leaves it
```

Add more hosts with **Add host** at the bottom of the sidebar, or in the config. A host is the address of a Unix
socket or of a server that listens on plain HTTP. HTTP is not encrypted, so use it only inside a network that is,
such as a tailnet. HTTPS and SSH addresses are not supported.

Alt takes the place of Cmd in the shortcuts of the official client, and Ctrl+Alt that of Option+Cmd. No shortcut
uses Super.

| Keys | |
|---|---|
| `Alt+Shift+P` | Command palette |
| `Alt+P`, `Alt+K` | Go to anything, change session |
| `Alt+N`, `Alt+T`, `Alt+W` | New session, new tab, close |
| `Alt+Shift+T` | Undo close |
| `Alt+D`, `Alt+Shift+D` | Split to the right, split down |
| `Ctrl+Alt` with an arrow | Go to the pane on that side |
| `Alt+Shift+Enter`, `Ctrl+Alt+Enter` | Zoom a pane, float it |
| `Alt+1` to `Alt+8`, `Alt+9` | Go to a tab, to the last one |
| `Alt+F`, `Alt+Shift+C` | Find, copy mode |
| `Alt+,` | Settings, with all shortcuts |

[docs/shortcuts.md](docs/shortcuts.md#rex-bloods-own-shortcuts) has the whole list. Shortcuts, key modes and actions
from Rex's `init.lua` work as they do in the official client. When two shortcuts have the same keys,
[this order](docs/shortcuts.md#which-shortcut-wins) says which one wins.

## Configure

Everything has a default. [docs/config.md](docs/config.md) describes `~/.config/rex-blood/config.toml`, which can be a read-only file from
Nix. rex-blood reads it again when it changes, and keeps the last good value of a setting with a mistake in it.

You can also write the config [in Lua](docs/config-lua.md), in `~/.config/rex-blood/init.lua`, with the functions
that you know from Rex's own `init.lua`:

```lua
rex.set("font.size", 13)
rex.bind("ctrl+b>c", "client.tab.new")
rex.host{ label = "Desk", endpoint = "http://desk:7297" }
```

By default the window follows the light or dark look of your desktop, and the terminals follow the window:

![The same window in the light look](docs/pictures/light.png)

If you come from [Rex Rune](https://github.com/shuv1337/rex-rune), `rex-blood import-rune` makes a config from its settings and shortcuts.

## Compared with the official client

The state is measured against the documentation of Rex 1.0.1 for the Mac. [docs/parity.md](docs/parity.md) has all 178
features one by one, what each of them lacks, and the tests that cover them. Each state here links to its section there.

| Feature | State | What is missing |
|---|---|---|
| Hosts over Unix sockets and plain HTTP, several at once | [done](docs/parity.md#hosts) | |
| Hosts over HTTPS or SSH | [missing](docs/parity.md#hosts) | Left out on purpose |
| Reconnecting, with input paused and a clear offline state | [done](docs/parity.md#hosts) | |
| Forwarding ports of another host | [done](docs/parity.md#hosts) | |
| Sidebar with sessions, folding, a filter, order by dragging, menus | [done](docs/parity.md#sessions-and-sidebar) | |
| Opening where you were | [partial](docs/parity.md#sessions-and-sidebar) | The font size changed with keys |
| Tabs in the sidebar or on top, dragging them, icons, names | [partial](docs/parity.md#tabs) | Tabs below or on the right, an icon for each agent |
| Sessions, tabs, splits, zoom, floating panes, in step with other clients | [done](docs/parity.md#panes) | |
| Dragging a pane by its header to another place | [done](docs/parity.md#panes) | |
| Closing with a question, and undoing it | [done](docs/parity.md#closing) | |
| Status of programs (OSC 7501, OSC 9;4) on tabs and sessions, "needs you" count, activity view | [partial](docs/parity.md#status-and-notifications) | A program's message on the tab itself |
| Desktop notifications that lead to the pane | [partial](docs/parity.md#status-and-notifications) | Sounds, a notification for the bell |
| Command palette, Go to Anything, list of sessions | [done](docs/parity.md#command-palette-and-menus) | |
| Shortcuts, key sequences and modes from `init.lua` and the config | [done](docs/parity.md#shortcuts) | |
| Changing shortcuts in the app | [done](docs/parity.md#shortcuts) | |
| Actions written in Lua, their questions, `rex do` | [done](docs/parity.md#actions-in-lua) | |
| Settings in the app and in a file, in TOML or Lua | [partial](docs/parity.md#settings) | About half of the Mac's settings, among them animations and cursor shaders |
| Themes, following the desktop's light and dark | [partial](docs/parity.md#themes) | An editor for themes |
| Fonts, weights, ligatures, fallbacks, line height | [partial](docs/parity.md#fonts-and-cursor) | Faces by name, letter spacing |
| Search in the history | [done](docs/parity.md#terminal) | |
| Scrolling through the history | [partial](docs/parity.md#terminal) | Smooth scrolling |
| Copy mode with the Mac's keys | [partial](docs/parity.md#terminal) | Changing its keys, running its steps as actions |
| Selection, clipboard, programs that use the clipboard (OSC 52) | [done](docs/parity.md#terminal) | |
| Images | [partial](docs/parity.md#terminal) | Sixel |
| Compose key, dead keys and input methods | [done](docs/parity.md#terminal) | |
| Links to pages and files | [partial](docs/parity.md#links-and-files) | A list of trusted links |
| Pasting and dropping files, uploads and downloads | [partial](docs/parity.md#links-and-files) | Folders for other hosts, downloading by path |
| Drop-down terminal | [partial](docs/parity.md#windows) | The compositor shows and hides it, not the app |
| Several windows | [partial](docs/parity.md#windows) | Moving a tab into a window of its own |
| Animations, touchpad gestures | [missing](docs/parity.md#windows) | |
| Screen readers | [missing](docs/parity.md#windows) | The window library's bridge is switched off |
| Managing the server: updates, pairing, Tailscale | [missing](docs/parity.md#managing-the-server) | Use the `rex` command |

## Documentation

To use it:

- [Configuration](docs/config.md): the files, all settings, hosts, themes
- [The config in Lua](docs/config-lua.md)
- [Shortcuts](docs/shortcuts.md): the whole list, your own, and which one wins
- [Nix](docs/nix.md): the Home Manager module
- [On your desktop](docs/desktop.md): notifications that bring the window forward, a drop-down terminal
- [Comparison](docs/parity.md): each feature of the official client, and how far rex-blood has it

To work on it:

- [Reading the code](docs/reading.md): where to start
- [Architecture](docs/architecture.md): how it is put together
- [The Rex server](docs/rex-protocol.md): what it does, as tried
- [Development](docs/development.md): build it, try a change, test it
- [Decisions](docs/decisions): what was decided, and the best argument against it

## Licence

[MIT](LICENSE). It contains work by others, listed in [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md).
