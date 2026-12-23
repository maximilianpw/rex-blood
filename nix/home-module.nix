{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.programs.rex-blood;
  toml = pkgs.formats.toml {};
in {
  options.programs.rex-blood = {
    enable = lib.mkEnableOption "rex-blood, an unofficial client for the Rex terminal multiplexer";

    package = lib.mkOption {
      type = lib.types.nullOr lib.types.package;
      default = pkgs.rex-blood or null;
      defaultText = lib.literalExpression "pkgs.rex-blood or null";
      description = "The rex-blood package. `null` writes the configuration without installing anything.";
    };

    settings = lib.mkOption {
      type = lib.types.submodule {freeformType = toml.type;};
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
        managed and doesn't change them. docs/config.md lists them all.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = lib.optional (cfg.package != null) cfg.package;

    xdg.configFile."rex-blood/config.toml" = lib.mkIf (cfg.settings != {}) {
      source = toml.generate "rex-blood-config.toml" cfg.settings;
    };
  };
}
