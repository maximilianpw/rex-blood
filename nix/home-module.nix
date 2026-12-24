self:
{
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
        use fails the build.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = lib.optional (cfg.package != null) cfg.package;

    xdg.configFile."rex-blood/config.toml" = lib.mkIf (cfg.settings != {}) {
      source =
        if cfg.package == null
        then generated
        else checked;
    };
  };
}
