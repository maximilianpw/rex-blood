self: {
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.programs.rex-blood;
  toml = pkgs.formats.toml {};
  generated = toml.generate "rex-blood-config.toml" cfg.settings;
  checked = pkgs.runCommandLocal "rex-blood-config.toml" {} ''
    if ! ${cfg.package}/bin/rex-blood check-config ${generated} 2> problems; then
      echo "rex-blood can't use all of programs.rex-blood.settings. Lines and columns are those of the file made from it:"
      cat problems
      exit 1
    fi >&2
    cp ${generated} $out
  '';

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
  };

  config = lib.mkIf cfg.enable {
    assertions =
      map (place: {
        assertion = false;
        message = "${place} is a Nix path, so rex-blood would get a copy of it in the Nix store. Write it as a string, in double quotes.";
      })
      (nixPaths "programs.rex-blood.settings" cfg.settings);

    home.packages = lib.optional (cfg.package != null) cfg.package;

    xdg.configFile."rex-blood/config.toml" = lib.mkIf (cfg.settings != {}) {
      source =
        if cfg.package == null
        then generated
        else checked;
    };
  };
}
