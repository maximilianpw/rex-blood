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
          settings = pkgs.lib.recursiveUpdate (fromTOML (builtins.readFile ../docs/examples/config.toml)) {
            appearance.dark_theme = "garden";
          };
          themes.garden = ''
            background = #101418
            foreground = #d0d8e0
          '';
        };
      }
    ];
  };

  # The module alone, for what it says about settings that it refuses.
  refused = pkgs.lib.evalModules {
    specialArgs = { inherit pkgs; };
    modules = [
      homeModule
      {
        options.assertions = pkgs.lib.mkOption { type = pkgs.lib.types.listOf pkgs.lib.types.raw; };
        config = {
          _module.freeformType = pkgs.lib.types.lazyAttrsOf pkgs.lib.types.raw;
          programs.rex-blood = {
            enable = true;
            package = null;
            settings = {
              font.family = "/fonts/are/not/paths";
              appearance.dark_theme = /themes/dark;
              hosts = [
                {
                  name = "Shed";
                  address = "/run/shed/rex.sock";
                }
                {
                  name = "Attic";
                  address = /run/attic/rex.sock;
                }
              ];
            };
          };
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

  # Blood trusts what rex.native says about C. This compares it with the headers.
  native-abi = run "native-abi" ''
    {
      sed -nE 's/^priv const ([A-Z_]+): i32 = (.+)$/#define REX_\1 (\2)/p' rex/native/*.blood
      cat ${./native-abi.c}
    } | clang -I pkg/ui -Werror=unused-macros -fsyntax-only -xc -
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
    test -s ${home.config.home-files}/.config/rex-blood/themes/garden
    ${home.config.home.path}/bin/rex-blood check-config $config
    touch $out
  '';

  home-module-refuses-paths =
    pkgs.runCommand "rex-blood-home-module-refuses-paths"
      {
        expected = ''
          programs.rex-blood.settings.appearance.dark_theme is a Nix path, so rex-blood would get a copy of it in the Nix store. Write it as a string, in double quotes.
          programs.rex-blood.settings.hosts[1].address is a Nix path, so rex-blood would get a copy of it in the Nix store. Write it as a string, in double quotes.
        '';
        actual = pkgs.lib.concatMapStrings (refusal: refusal.message + "\n") refused.config.assertions;
        passAsFile = [
          "expected"
          "actual"
        ];
      }
      ''
        diff -u "$expectedPath" "$actualPath"
        touch $out
      '';
}
