# Nix

The flake's Home Manager module, `homeModules.default`, adds `programs.rex-blood`. It installs rex-blood, writes its
config and stops the build when something in it is wrong. The [README](../README.md#install) shows how to import it.

`settings` becomes `config.toml` as it is, so its names are those in [config.md](config.md#settings) and
[shortcuts.md](shortcuts.md#in-the-config):

```nix
let
  bind = keys: action: {inherit keys action;};
  free = keys: {inherit keys;};
in {
  programs.rex-blood = {
    enable = true;

    settings = {
      font.size = 13;
      appearance = {
        mode = "system";
        dark_theme = "midnight";
      };

      hosts = [
        {
          name = "Build machine";
          address = "http://build.example:7297";
        }
      ];

      shortcuts = {
        bindings =
          [
            (bind "alt+n" "session.new")
            (bind "alt+backspace" "pane.send_key" // {args.key = "ctrl+u";})
            (bind "alt+g" "client.find.next" // {when = "searching";})
          ]
          ++ builtins.genList (n:
            bind "alt+[Digit${toString (n + 1)}]" "client.tab.goto" // {args.index = n + 1;})
          3;
        removals = [
          (free "ctrl+shift+n")
          (free "ctrl+k" // {action = "session.switch";})
        ];
      };
    };
  };
}
```

- TOML has no `null`, so leave a setting out instead of setting it to `null`, and write a shortcut without an action as
  a removal.
- Write every path in `settings` as a string, in double quotes. Nix copies a path of its own kind, such as `./notes`,
  into its store, and rex-blood would then use the copy. The module refuses one and says which setting it is.
- The module installs the flake's own package. Set `package` to use another one. With `package = null` it installs
  nothing and doesn't check the files.

## Lua and themes

For [a config in Lua](config-lua.md) set `lua` and leave out `settings`. It is a directory such as `./rex-blood`, with
an `init.lua` and what that requires, or a single file, or the text of one:

```nix
programs.rex-blood = {
  enable = true;
  lua = ''
    rex.set("font.size", 13)
    rex.bind("alt+n", "session.new")
  '';
};
```

`themes` is a set of [themes of your own](config.md#themes-of-your-own). Each is a file, such as
`themes.garden = ./garden.itermcolors`, or the text of one, and its name is the one that the config uses.

## Mistakes stop the build

Building your configuration runs `rex-blood check-config` on the files, so a mistake stops `home-manager switch`. A
warning doesn't.

```
/build/rex-blood/config.toml:2:1: font.siz: There is no such setting. Did you mean font.size?
rex-blood can't use all of programs.rex-blood's config and themes. The files made from them are in /nix/store/...-rex-blood-config
```

The build can't see your home directory or your environment, so a config in Lua has to do without what it looks for in
them.

## Shortcuts from several modules

When several modules set `bindings`, Nix joins their lists, and `removals` don't take anything out of them. To change a
shortcut from a shared module, bind its keys again with `lib.mkAfter`, because the later one is tried first. Bind them
to `client.key.forward` to give them to the program in the pane:

```nix
programs.rex-blood.settings.shortcuts.bindings = lib.mkAfter [
  {
    keys = "alt+n";
    action = "client.key.forward";
  }
];
```

## Coming from Rex Rune

`rex-blood import-rune` reads Rex Rune's own `workspace.json` and `shortcuts.json` from `~/.config/rex-rune`, or from
the directory you name. Settings and shortcuts become a `config.toml`, hosts and recent sessions become a `state.toml`,
and whatever has no counterpart is listed by name. It never replaces a file. With `--to DIRECTORY` it writes both files
there, so that you can look at them first or copy from them.

If a Nix module wrote Rex Rune's config for you, these are the new names:

| Rex Rune | rex-blood |
|---|---|
| `font_family`, `font_size`, `font_fallbacks` | `font.family`, `font.size`, `font.fallbacks` |
| `font_size_unit` | Always points. Take 0.75 times a size in pixels. |
| `terminal.font.weight`, `terminal.font.bold_weight` | `font.weight`, `font.bold_weight` |
| `terminal.font.line_height = 10` (per cent added) | `font.line_height = 1.1` |
| `match_system_appearance = true` | `appearance.mode = "system"` |
| `dark_chrome_theme`, `light_chrome_theme` | `appearance.dark_theme`, `appearance.light_theme`, with `-` for `_` |
| `terminal_theme = "follow_chrome"` | `appearance.terminal_theme = "follow_window"` |
| `terminal_theme = "named:x"` | `appearance.terminal_theme = "x"` |
| `interface.background_opacity` | `appearance.background_opacity` |
| `sidebar_open`, `sidebar_width` | `sidebar.open`, `sidebar.width` |
| `vertical_tabs = true` | `tabs.position = "sidebar"` |
| `interface.tab_icon_count`, `interface.tab_icon_color` | `tabs.icon_count`, `tabs.icon_color`, with `active_panes` for `active_pane` and `active_tabs` for `active_tab` |
| `terminal.new_tab_cwd`, or `terminal.new_tab_cwd_path` if that is `"custom"` | `tabs.new_tab_directory` |
| `generated_titles` | `tabs.prefer_generated_titles` |
| `pane_density`, `pane_header`, `pane_padding` | `panes.density`, `panes.headers` with `hover` for `on_hover`, `panes.padding` |
| `interface.pane_padding_vertical` | `panes.padding_vertical` |
| `interface.fade_inactive_panes` | `panes.fade_inactive` |
| `interface.fade_inactive_pane_headers` | `panes.fade_inactive_headers` |
| `interface.fade_pane_headers_in_inactive_window` | `panes.fade_headers_in_inactive_window` |
| `interface.highlight_active_pane` | `panes.highlight_active` |
| `interface.focus_follows_mouse` | `panes.focus_follows_mouse` |
| `notifications.system_notifications` | `notifications.desktop` |
| The rest of `notifications.*` | The same names |
| `terminal.copy_on_selection` | `clipboard.copy_on_select` |
| `terminal.cursor_style`, `terminal.cursor_blink`, `terminal.scroll_multiplier`, `terminal.links_open_apps` | The same names |
| `interface.close_confirm`, `interface.undo_close` | `closing.confirm`, `closing.undo` |
| `client_label`, `local_rex_config` | `client.label`, `client.local_rex_config` |
| `hosts = [ { label; endpoint; } ]` | `hosts = [ { name; address; } ]`, with `http://` for `ws://`. Leave out this computer's own server. |
| `hosts[].remote_control` | `hosts[].remote_control`, or `client.remote_control` for this computer's own server |
| `shortcuts = [ { keys; action; args; } ]` | `shortcuts.bindings`, the same entries |
| `args.when = "searching"` | `when = "searching"`. The old form works too, for `client.find.next` and `client.find.previous` only. |
| `{ keys; action = null; }` | `{ keys; }` in `shortcuts.removals` |
| `recorded_shortcuts = [ { keys; action; remove = true; } ]` | `{ keys; action; }` in `shortcuts.removals` |
