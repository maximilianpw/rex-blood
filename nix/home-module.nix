self: {
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.programs.rex-blood;
  toml = pkgs.formats.toml {};
  generated = pkgs.linkFarm "rex-blood-config" (
    lib.optionalAttrs (cfg.settings != {}) {
      "config.toml" = toml.generate "rex-blood-config.toml" cfg.settings;
    }
    // lib.mapAttrs' (name: theme:
      lib.nameValuePair "themes/${name}" (
        if lib.types.path.check theme
        then theme
        else pkgs.writeText "rex-blood-theme" theme
      ))
    cfg.themes
  );
  checked = pkgs.runCommandLocal "rex-blood-config" {} ''
    if ! ${cfg.package}/bin/rex-blood check-config ${generated}/config.toml 2> problems; then
      echo "rex-blood can't use all of programs.rex-blood's settings and themes. Lines and columns are those of the files made from them:"
      cat problems
      exit 1
    fi >&2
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
      extraDescription = "`null` installs nothing and leaves the settings unchecked.";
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
      (nixPaths "programs.rex-blood.settings" cfg.settings);

    home.packages = lib.optional (cfg.package != null) cfg.package;

    xdg.configFile =
      lib.optionalAttrs (cfg.settings != {}) {"rex-blood/config.toml".source = "${files}/config.toml";}
      // lib.mapAttrs' (name: _: lib.nameValuePair "rex-blood/themes/${name}" {source = "${files}/themes/${name}";}) cfg.themes;
  };
}
