# rex-blood

A desktop client for [Rex](https://www.superlogical.com/rex), the terminal multiplexer, on Linux. It is written in
[Blood](https://github.com/anomalyco/blood).

**This is an unofficial project.** It is not made, checked or supported by Superlogical, who make Rex and its official
apps.

rex-blood shows the hosts, sessions, tabs and panes of your Rex servers in a native window. The servers keep
everything: closing rex-blood detaches, and all programs run on.

![Three panes with an editor, a test run and a server. In the sidebar an agent on another host needs input.](docs/pictures/dark.png)

It is young, and so is the language it is written in. Expect rough edges, and see
[what is missing](#compared-with-the-official-client).

## Install

You need x86-64 Linux with Wayland or X11, a Vulkan driver, a CPU with AVX2, and a server of Rex 1.0.1 or later. It was
mostly tried in Hyprland and Sway, and only briefly on X11. The package brings the fonts it uses by default.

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

Both follow `main`. To stay on [a release](https://tangled.org/maximilian.pw/rex-blood/tags), add its tag to the
address:

```sh
nix run 'git+https://tangled.org/maximilian.pw/rex-blood?ref=refs/tags/v0.1.0'
```

[docs/nix.md](docs/nix.md) has more examples. The same repository is on
[GitHub](https://github.com/maximilianpw/rex-blood) as a mirror.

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

Everything has a default. [docs/config.md](docs/config.md) describes `~/.config/rex-blood/config.toml`, which can be a
read-only file from Nix. rex-blood reads it again when it changes, and keeps the last good value of a setting with a
mistake in it.

You can also write the config [in Lua](docs/config-lua.md), in `~/.config/rex-blood/init.lua`, with the functions
that you know from Rex's own `init.lua`:

```lua
rex.set("font.size", 13)
rex.bind("ctrl+b>c", "client.tab.new")
rex.host{ label = "Desk", endpoint = "http://desk:7297" }
```

By default the window follows the light or dark look of your desktop, and the terminals follow the window:

![The same window in the light look](docs/pictures/light.png)

If you come from [Rex Rune](https://github.com/shuv1337/rex-rune), `rex-blood import-rune` makes a config from its
settings and shortcuts.

## Compared with the official client

Much of what Rex 1.0.1 for the Mac does works here too. These are the larger gaps:

- hosts over HTTPS or SSH, which are left out on purpose
- managing the server: updates, pairing, Tailscale. Use the `rex` command.
- about half of the Mac's settings, and an editor for themes
- smooth scrolling and Sixel images
- tabs below or on the right, and moving a tab into a window of its own
- choosing the sounds
- sending folders to other hosts, and downloading a file by its path
- animations, touchpad gestures and screen readers

[docs/parity.md](docs/parity.md) has every feature and what each of them lacks.

## Documentation

To use it:

- [Configuration](docs/config.md): the files, all settings, hosts, themes
- [The config in Lua](docs/config-lua.md)
- [Shortcuts](docs/shortcuts.md): the whole list, your own, and which one wins
- [Nix](docs/nix.md): the Home Manager module
- [On your desktop](docs/desktop.md): notifications that bring the window forward, a drop-down terminal
- [Comparison](docs/parity.md): each feature of the official client, and how far rex-blood has it

To work on it:

- [Architecture](docs/architecture.md): how it is put together
- [The Rex server](docs/rex-protocol.md): what it does, as tried
- [Development](docs/development.md): build it, try a change, test it
- [Decisions](docs/decisions): what was decided, and the best argument against it

## Licence

[MIT](LICENSE). It contains work by others, listed in [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md).
