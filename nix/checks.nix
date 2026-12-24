{
  pkgs,
  rex-blood,
  home-manager,
  homeModule,
}:
let
  run =
    name: command:
    rex-blood.overrideAttrs {
      name = "rex-blood-${name}";
      buildPhase = command;
      installPhase = "touch $out";
      dontFixup = true;
      doInstallCheck = false;
    };

  home = home-manager.lib.homeManagerConfiguration {
    inherit pkgs;
    modules = [
      homeModule
      {
        manual.manpages.enable = false;
        home = {
          username = "someone";
          homeDirectory = "/home/someone";
          stateVersion = "26.11";
        };
        programs.rex-blood = {
          enable = true;
          settings = fromTOML (builtins.readFile ../docs/examples/config.toml);
        };
      }
    ];
  };
in
{
  inherit rex-blood;

  check = run "check" "blood check rex";

  # Advice counts too, but doesn't change the exit status.
  lint = run "lint" ''
    blood lint rex | tee lint.log
    grep -q '^ok: 0 lint findings' lint.log
  '';

  test =
    (run "test" ''
      blood test rex | tee test.log
      grep -q ' picked=[1-9]' test.log
    '').overrideAttrs
      {
        # pkg/ui draws a window that isn't shown with this software GPU, and asks fontconfig for a font
        # called "monospace", which only fontconfig's own rules turn into a monospaced one.
        VK_DRIVER_FILES = "${pkgs.mesa}/share/vulkan/icd.d/lvp_icd.x86_64.json";
        FONTCONFIG_FILE = pkgs.makeFontsConf {
          fontDirectories = [ pkgs.dejavu_fonts ];
          includes = [ "${pkgs.fontconfig.out}/etc/fonts/conf.d" ];
        };
      };

  home-module = pkgs.runCommand "rex-blood-home-module" { } ''
    config=${home.config.home-files}/.config/rex-blood/config.toml
    test -s $config
    ${home.config.home.path}/bin/rex-blood check-config $config
    touch $out
  '';
}
