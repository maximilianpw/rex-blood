{
  description = "rex-blood: an unofficial desktop client for Rex, written in Blood";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/1e69be93f90631933f1b6cb823bc985c152d2575";
    # nixpkgs' Blood recipe alone: Blood 0.0.19, which this nixpkgs does not have.
    blood-recipe = {
      url = "file+https://raw.githubusercontent.com/NixOS/nixpkgs/0d10570cb71a5014b4d9904f4c6c20c0546b6bad/pkgs/by-name/bl/blood/package.nix";
      flake = false;
    };
  };

  outputs =
    { nixpkgs, blood-recipe, ... }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      inherit (pkgs) lib;
      blood = pkgs.callPackage blood-recipe.outPath { };

      uiLibraries = with pkgs; [
        wayland
        libxkbcommon
        libxcb
        wgpu-native
        harfbuzz
        fontconfig
        freetype
        dbus
      ];
      # pkg/ui looks for these headers under /usr/include.
      uiCflags = toString [
        "-isystem ${lib.getDev pkgs.freetype}/include/freetype2"
        "-isystem ${lib.getDev pkgs.harfbuzz}/include/harfbuzz"
        "-isystem ${lib.getDev pkgs.dbus}/include/dbus-1.0"
        "-isystem ${lib.getLib pkgs.dbus}/lib/dbus-1.0/include"
      ];

      bterm = pkgs.stdenv.mkDerivation {
        pname = "bterm";
        inherit (blood) version;
        src = pkgs.runCommand "bterm-workspace-${blood.version}" { } ''
          mkdir $out
          cp -R ${blood.src}/{std,pkg} $out/
          mkdir $out/apps
          cp -R ${blood.src}/apps/bterm $out/apps/
          echo 'Workspace { members: ["std", "pkg/**", "apps/*"] }' > $out/workspace.blood
        '';
        nativeBuildInputs = [
          blood
          pkgs.autoPatchelfHook
        ];
        buildInputs = uiLibraries ++ [ pkgs.vulkan-loader ];
        # wgpu-native opens libvulkan.so.1 with dlopen, which ignores the program's RUNPATH unless the
        # library is already loaded.
        preFixup = "patchelf --add-needed libvulkan.so.1 $out/bin/bterm";
        env.NIX_CFLAGS_COMPILE = uiCflags;
        buildPhase = ''
          export HOME=$TMPDIR BLOOD_DB=$TMPDIR/blood-db
          export BLOOD_JOBS=$NIX_BUILD_CORES BLOOD_THREADS=$NIX_BUILD_CORES
          blood build --dev bterm.main -o bterm
        '';
        installPhase = ''
          install -Dm755 bterm $out/bin/bterm
        '';
      };
    in
    {
      packages.${system} = {
        inherit blood bterm;
      };
    };
}
