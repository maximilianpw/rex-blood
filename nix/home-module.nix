self: {
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.programs.rex-blood;
  toml = pkgs.formats.toml {};
  file = name: given:
    if lib.types.path.check given
    then given
    else pkgs.writeText name given;

  generated = pkgs.symlinkJoin {
    name = "rex-blood-config";
    paths = [
      (pkgs.linkFarm "rex-blood-config-files" (
        lib.optionalAttrs (cfg.settings != {}) {
          "config.toml" = toml.generate "rex-blood-config.toml" cfg.settings;
        }
        // lib.mapAttrs' (name: theme: lib.nameValuePair "themes/${name}" (file "rex-blood-theme" theme)) cfg.themes
      ))
    ];
    # Only here can a directory that another derivation makes be told from a file.
    postBuild = lib.optionalString (cfg.lua != null) ''
      lua="${file "rex-blood-init.lua" cfg.lua}"
      if [ -d "$lua" ]; then
        cp -rs --no-preserve=mode "$lua/." $out
      else
        ln -s "$lua" $out/init.lua
      fi
      if [ ! -f $out/init.lua ]; then
        echo "programs.rex-blood.lua has to be the text of init.lua, a file in the Nix store or a directory there with an init.lua in it, but it is $lua" >&2
        exit 1
      fi
    '';
  };
  checked = pkgs.runCommandLocal "rex-blood-config" {} ''
    ln -s ${generated} rex-blood
    if ! XDG_CONFIG_HOME=$PWD ${cfg.package}/bin/rex-blood check-config; then
      echo "rex-blood can't use all of programs.rex-blood's config and themes. The files made from them are in ${generated}" >&2
      exit 1
    fi
    ln -s ${generated} $out
  '';
  files =
    if cfg.package == null
    then generated
    else checked;

  # The places of values like ./theme, which Nix copies into its store when it writes the file.
  nixPaths = place: value:
    if builtins.isPath value
    then [place]
    else if lib.isStringLike value
    then []
    else if lib.isAttrs value
    then lib.concatLists (lib.mapAttrsToList (name: nixPaths "${place}.${name}") value)
    else if lib.isList value
    then lib.concatLists (lib.imap0 (i: nixPaths "${place}[${toString i}]") value)
    else [];
in {
  options.programs.rex-blood = {
    enable = lib.mkEnableOption "rex-blood, an unofficial client for the Rex terminal multiplexer";

    package = lib.mkPackageOption (self.packages.${pkgs.stdenv.hostPlatform.system} or {}) "rex-blood" {
      nullable = true;
      pkgsText = "rex-blood.packages.\${system}";
      extraDescription = "`null` installs nothing and leaves the config unchecked.";
    };

    settings = lib.mkOption {
      type = toml.type;
      default = {};
      example = lib.literalExpression ''
        {
          font.size = 13;
          appearance.dark_theme = "catppuccin-mocha";
          shortcuts.bindings = [
            { keys = "alt+t"; action = "client.tab.new"; }
          ];
        }
      '';
      description = ''
        Written to {file}`$XDG_CONFIG_HOME/rex-blood/config.toml`. rex-blood shows these settings as
        managed and doesn't change them. docs/config.md lists them all. A setting that rex-blood can't
        use fails the build. Write a path as a string, because Nix would copy anything else into its store.
      '';
    };

    lua = lib.mkOption {
      type = lib.types.nullOr (lib.types.either lib.types.path lib.types.lines);
      default = null;
      example = lib.literalExpression ''
        '''
          rex.set("font.size", 13)
          rex.bind("alt+t", "client.tab.new")
        '''
      '';
      description = ''
        The config in Lua, in place of {option}`programs.rex-blood.settings`: the text of `init.lua`, a file,
        or a directory with an `init.lua` in it. Everything in the directory goes to
        {file}`$XDG_CONFIG_HOME/rex-blood`, so `require` finds the files beside `init.lua`. A file goes there alone.
        A mistake fails the build, as in {option}`programs.rex-blood.settings`, and a warning doesn't.
      '';
    };

    themes = lib.mkOption {
      type = lib.types.attrsOf (lib.types.either lib.types.path lib.types.lines);
      default = {};
      example = lib.literalExpression ''
        {
          garden = ./garden.itermcolors;
          slate = '''
            background = #101418
            foreground = #d0d8e0
          ''';
        }
      '';
      description = ''
        Themes by the name that the settings use for them, each as a file or as its text. A theme is
        one for Ghostty or one of iTerm2's `.itermcolors`. They go to
        {file}`$XDG_CONFIG_HOME/rex-blood/themes`. One that rex-blood can't use fails the build.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    assertions =
      map (place: {
        assertion = false;
        message = "${place} is a Nix path, so rex-blood would get a copy of it in the Nix store. Write it as a string, in double quotes.";
      })
      (nixPaths "programs.rex-blood.settings" cfg.settings)
      ++ [
        {
          assertion = cfg.lua == null || cfg.settings == {};
          message = "programs.rex-blood.settings and programs.rex-blood.lua are both set. rex-blood would read the settings and never the Lua, so keep one of them.";
        }
      ];

    home.packages = lib.optional (cfg.package != null) cfg.package;

    xdg.configFile."rex-blood" = lib.mkIf (cfg.settings != {} || cfg.lua != null || cfg.themes != {}) {
      source = files;
      recursive = true;
    };
  };
}
