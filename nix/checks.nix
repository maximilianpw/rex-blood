{
  pkgs,
  rex-blood,
  home-manager,
  homeModule,
}: let
  run = name: command:
    rex-blood.overrideAttrs {
      name = "rex-blood-${name}";
      buildPhase = command;
      installPhase = "touch $out";
      dontFixup = true;
      doInstallCheck = false;
    };

  home = options:
    (home-manager.lib.homeManagerConfiguration {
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
          programs.rex-blood.enable = true;
        }
        {programs.rex-blood = options;}
      ];
    }).config;
  files = options: (home options).xdg.configFile."rex-blood".source;
  garden = ''
    background = #101418
    foreground = #d0d8e0
  '';

  refusing = message: options:
    pkgs.testers.testBuildFailure' {
      drv = files options;
      expectedBuilderLogEntries = [message];
    };

  # Without Home Manager, which throws when an assertion fails.
  refused = pkgs.lib.evalModules {
    specialArgs = {inherit pkgs;};
    modules = [
      homeModule
      {
        options.assertions = pkgs.lib.mkOption {type = pkgs.lib.types.listOf pkgs.lib.types.raw;};
        config = {
          _module.freeformType = pkgs.lib.types.lazyAttrsOf pkgs.lib.types.raw;
          programs.rex-blood = {
            enable = true;
            package = null;
            lua = ''rex.set("font.size", 13)'';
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
in {
  inherit rex-blood;

  check = run "check" "blood check rex";

  # `blood lint` succeeds even when it has advice.
  lint = run "lint" ''
    blood lint rex | tee lint.log
    grep -q '^ok: 0 lint findings' lint.log
  '';

  # The rule is in "Where a file goes" of docs/development.md.
  folders = run "folders" ''
    bad=0
    while read -r folder; do
      case ''${folder##*/} in
        util | utils | misc | helpers | common | shared)
          echo "$folder: name the folder after its topic"
          bad=1
          ;;
      esac
      count=$(find "$folder" -maxdepth 1 -name '*.blood' ! -name '*_tests.blood' ! -name package.blood | wc -l)
      if [ "$count" -gt 25 ]; then
        echo "$folder: $count files, and 25 is the limit. Move those of one topic into a folder"
        bad=1
      fi
    done < <(find rex -type d)
    [ "$bad" = 0 ]
  '';

  # The links in the docs that lead to a file or a heading of this repository.
  links = pkgs.testers.lycheeLinkCheck {
    site = ../.;
    relocatable = true;
  };

  native-abi = run "native-abi" ''
    {
      sed -nE 's/^(priv )?const ([A-Z_]+): i32 = (.+)$/#define REX_\2 (\3)/p' rex/native/*.blood
      cat ${./native-abi.c}
    } | clang -I pkg/ui -U_FORTIFY_SOURCE -D_FORTIFY_SOURCE=0 -Werror=unused-macros -fsyntax-only -xc -
  '';

  test =
    (run "test" ''
      # Socket files have to fit in 104 bytes on a Mac.
      ${pkgs.lib.optionalString pkgs.stdenv.hostPlatform.isDarwin "export TMPDIR=$(mktemp -d /tmp/rb.XXXXXX)"}
      blood test rex | tee test.log
      grep -q ' picked=[1-9]' test.log
    '').overrideAttrs
    ({
        # Blood stops a test after 30 seconds, which the random ones can need on a busy machine.
        BLOOD_TEST_TIMEOUT_MS = "120000";
        __darwinAllowLocalNetworking = true;
      }
      // pkgs.lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
        # A software GPU draws the windows, which are never shown. Only fontconfig's own rules turn
        # "monospace" into a font.
        VK_DRIVER_FILES = "${pkgs.mesa}/share/vulkan/icd.d/lvp_icd.x86_64.json";
        FONTCONFIG_FILE = pkgs.makeFontsConf {
          fontDirectories = [pkgs.dejavu_fonts];
          includes = ["${pkgs.fontconfig.out}/etc/fonts/conf.d"];
        };
      });

  home-module = let
    someone = home {
      settings = pkgs.lib.recursiveUpdate (fromTOML (builtins.readFile ../docs/examples/config.toml)) {
        appearance.dark_theme = "garden";
      };
      themes = {inherit garden;};
    };
  in
    pkgs.runCommand "rex-blood-home-module" {} ''
      config=${someone.home-files}/.config
      test -s $config/rex-blood/config.toml
      test -s $config/rex-blood/themes/garden
      XDG_CONFIG_HOME=$config ${someone.home.path}/bin/rex-blood check-config
      touch $out
    '';

  home-module-lua = let
    someone = home {
      lua = pkgs.linkFarm "lua-of-someone" {
        "init.lua" = pkgs.writeText "init.lua" ''
          require("keys.tabs")
          rex.set("appearance.dark_theme", "garden")
          rex.action{ name = "only_a_warning" }
        '';
        "keys/tabs.lua" = pkgs.writeText "tabs.lua" ''rex.bind("alt+t", "client.tab.new")'';
        "themes/own" = pkgs.writeText "own" garden;
      };
      themes = {inherit garden;};
    };
    merged = files (
      pkgs.lib.mkMerge [
        {lua = pkgs.lib.mkAfter "rex.mode(name)";}
        {lua = ''local name = "resize"'';}
        {lua = pkgs.lib.mkIf false "This isn't Lua.";}
      ]
    );
  in
    pkgs.runCommand "rex-blood-home-module-lua" {} ''
      config=${someone.home-files}/.config
      test -s $config/rex-blood/init.lua
      test -s $config/rex-blood/keys/tabs.lua
      test -s $config/rex-blood/themes/own
      test -s $config/rex-blood/themes/garden
      XDG_CONFIG_HOME=$config ${someone.home.path}/bin/rex-blood check-config
      printf 'local name = "resize"\nrex.mode(name)' | cmp - ${merged}/init.lua
      cmp ${../docs/examples/init.lua} ${files {lua = ../docs/examples/init.lua;}}/init.lua
      touch $out
    '';

  home-module-refuses-mistakes = pkgs.linkFarm "rex-blood-home-module-refuses-mistakes" {
    settings = refusing "font.size: Use a number from 8 to 48." {settings.font.size = 99;};
    module = refusing "keys.lua:2: font.size: Use a number from 8 to 48." {
      lua = pkgs.linkFarm "lua-with-a-mistake" {
        "init.lua" = pkgs.writeText "init.lua" ''require("keys")'';
        "keys.lua" = pkgs.writeText "keys.lua" "\nrex.set('font.size', 99)";
      };
    };
    no-init-lua = refusing "or a directory there with an init.lua in it" {
      package = null;
      lua = ../docs/decisions;
    };
    init-lua-folder = refusing "or a directory there with an init.lua in it" {
      package = null;
      lua = pkgs.linkFarm "lua-in-a-folder" {"init.lua/init.lua" = ../docs/examples/init.lua;};
    };
    # The examples are one config.toml and one init.lua, and only the first would be read.
    both-files = refusing "rex-blood can't use all of programs.rex-blood's config" {
      lua = ../docs/examples;
    };
  };

  home-module-assertions =
    pkgs.runCommand "rex-blood-home-module-assertions"
    {
      expected = ''
        programs.rex-blood.settings.appearance.dark_theme is a Nix path, so rex-blood would get a copy of it in the Nix store. Write it as a string, in double quotes.
        programs.rex-blood.settings.hosts[1].address is a Nix path, so rex-blood would get a copy of it in the Nix store. Write it as a string, in double quotes.
        programs.rex-blood.settings and programs.rex-blood.lua are both set. rex-blood would read the settings and never the Lua, so keep one of them.
      '';
      actual = pkgs.lib.concatMapStrings (failed: failed.message + "\n") (
        pkgs.lib.filter (one: !one.assertion) refused.config.assertions
      );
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
