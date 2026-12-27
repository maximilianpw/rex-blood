# rex-blood

A desktop client for the [Rex](https://www.superlogical.com/rex) terminal multiplexer on Linux and macOS, written in
[Blood](https://github.com/anomalyco/blood).

**This is an unofficial project.** It is not built, reviewed or supported by Superlogical, who make Rex and its
official apps.

rex-blood shows the hosts, sessions, tabs and panes from your Rex servers in a native window. Everything stays on the
servers: closing rex-blood detaches, and all programs keep running.

![Three panes with an editor, a test run and a server. In the sidebar an agent on another host needs input.](docs/pictures/dark.png)

Both rex-blood and Blood are young. Expect rough edges, and see [what is missing](#compared-with-the-official-client).

## Install

You need x86-64 Linux with Wayland or X11, a Vulkan driver, a CPU with AVX2, and a server running Rex 1.0.1 or later.
It has been tested mostly on Hyprland and Sway, and only briefly on X11. The package includes its default fonts.

Or you need a Mac with Apple silicon and macOS 15 or later. The package has `Applications/rex-blood.app`, which is signed
on the computer that builds it and not notarized. The Mac version is new and has been tried on one Mac.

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

Both follow `main`. Add `?ref=release` to the address to follow the
[releases](https://tangled.org/maximilian.pw/rex-blood/tags) instead, or `?ref=refs/tags/` and a tag to stay on one:

```sh
nix run 'git+https://tangled.org/maximilian.pw/rex-blood?ref=release'
```

[docs/nix.md](docs/nix.md) has more examples. The repository is also mirrored on
[GitHub](https://github.com/maximilianpw/rex-blood).

## Use

```sh
rex-blood                                 # this computer's Rex server
rex-blood --server http://desk:7297       # another one
rex-blood attach                          # one terminal of a session, in the terminal you are in. Ctrl+] leaves it
```

Add more hosts with **Add host** at the bottom of the sidebar, or in the config. A host is either a Unix socket
address or a plain HTTP server address. HTTP is unencrypted, so use it only over an encrypted network, such as a
tailnet. HTTPS and SSH addresses are not supported.

Where the official client uses Cmd and Option+Cmd, rex-blood uses Alt and Ctrl+Alt on Linux, and the same keys as that
client on a Mac. No shortcut uses Super. These are the ones on Linux:

| Keys | |
|---|---|
| `Alt+Shift+P` | Command palette |
| `Alt+P`, `Alt+K` | Go to anything, switch session |
| `Alt+N`, `Alt+T`, `Alt+W` | New session, new tab, close |
| `Alt+Shift+T` | Undo close |
| `Alt+D`, `Alt+Shift+D` | Split right, split down |
| `Ctrl+Alt` with an arrow | Move to the pane in that direction |
| `Alt+Shift+Enter`, `Ctrl+Alt+Enter` | Zoom pane, float pane |
| `Alt+1` to `Alt+8`, `Alt+9` | Go to tab, go to last tab |
| `Alt+F`, `Alt+Shift+C` | Find, copy mode |
| `Alt+,` | Settings (includes all shortcuts) |

[docs/shortcuts.md](docs/shortcuts.md#rex-bloods-own-shortcuts) has the full list. Shortcuts, key modes and actions
from Rex's `init.lua` work as in the official client. When two shortcuts use the same keys,
[this order](docs/shortcuts.md#which-shortcut-wins) decides which one wins.

## Configure

Everything has a default. [docs/config.md](docs/config.md) documents `~/.config/rex-blood/config.toml`, which can be a
read-only file from Nix. rex-blood reloads it on change and keeps the last valid value for any invalid setting.

You can also write the config [in Lua](docs/config-lua.md) at `~/.config/rex-blood/init.lua`, using functions familiar
from Rex's `init.lua`:

```lua
rex.set("font.size", 13)
rex.bind("ctrl+b>c", "client.tab.new")
rex.host{ label = "Desk", endpoint = "http://desk:7297" }
```

By default, the window follows your desktop's light or dark appearance, and the terminals follow the window:

![The same window in light mode](docs/pictures/light.png)

If you're coming from [Rex Rune](https://github.com/shuv1337/rex-rune), `rex-blood import-rune` generates a config
from its settings and shortcuts.

## Speed

| | |
|---|---|
| Startup to first frame | 69 ms |
| Key press to rendered character | 1.6 ms |
| Idle CPU time | 0.25 ms a second |
| Memory with one new session | 65 MiB |

The first two are medians over 20 starts and 104 key presses. All were measured in December 2026 on a Ryzen AI 9 HX 370
with its integrated Radeon 890M, in a 1920×1080 window on headless Sway, with a Rex server on the same machine. A
physical keyboard and display add their own latency, as does the network to a remote host.

## Compared with the official client

Much of what Rex 1.0.1 for Mac does works here too. The larger gaps are:

- hosts over HTTPS or SSH (intentionally omitted)
- server management: updates, pairing and Tailscale (use the `rex` command)
- about half of the Mac client's settings, and a theme editor
- smooth scrolling and Sixel images
- tabs on the bottom or right, and moving a tab into its own window
- choosing sounds
- sending folders to other hosts, and downloading a file by path
- animations, touchpad gestures and screen readers

[docs/parity.md](docs/parity.md) lists every feature and what each one lacks.

## Documentation

To use it:

- [Configuration](docs/config.md): config files, all settings, hosts and themes
- [Lua configuration](docs/config-lua.md)
- [Shortcuts](docs/shortcuts.md): full list, custom bindings and precedence
- [Nix](docs/nix.md): the Home Manager module
- [On your desktop](docs/desktop.md): notifications that focus the window, and a drop-down terminal
- [Comparison](docs/parity.md): each official-client feature and how much of it rex-blood supports

To work on it:

- [Architecture](docs/architecture.md): how it is put together
- [The Rex server](docs/rex-protocol.md): server behaviour as observed
- [Development](docs/development.md): building, making changes and testing
- [Decisions](docs/decisions): what was decided, and the best argument against it

## Licence

[MIT](LICENSE). It contains work by others, listed in [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md).
