{
  description = "rex-blood: an unofficial desktop client for Rex, written in Blood";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/1e69be93f90631933f1b6cb823bc985c152d2575";
    # nixpkgs' Blood recipe alone: Blood 0.0.19, which this nixpkgs does not have.
    blood-recipe = {
      url = "file+https://raw.githubusercontent.com/NixOS/nixpkgs/0d10570cb71a5014b4d9904f4c6c20c0546b6bad/pkgs/by-name/bl/blood/package.nix";
      flake = false;
    };
    # Only `nix flake check` uses it, to try the Home Manager module.
    home-manager = {
      url = "github:nix-community/home-manager/ed41c13dd52700787c21d860c1a916e142d2bd44";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      blood-recipe,
      home-manager,
    }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      blood = pkgs.callPackage blood-recipe.outPath { };
      # The pinned nixpkgs has 1.0.2, which goes past the end of its memory for a link with a very long address.
      # Delete this override when it has 1.1.0 or newer.
      libghostty-vt = pkgs.libghostty-vt.overrideAttrs {
        version = "1.1.0";
        src = pkgs.fetchFromGitHub {
          owner = "ghostty-org";
          repo = "ghostty";
          tag = "vt-1.1.0";
          hash = "sha256-hRDIEARWdJJ46XNc8NIYT7jVFsB8dL/Vsye8zNywfoc=";
        };
      };
      blood-cc = pkgs.callPackage ./nix/blood-cc.nix { inherit blood libghostty-vt; };
      blood-packages = pkgs.callPackage ./nix/blood-packages.nix { inherit blood; };
      rex-blood = pkgs.callPackage ./nix/package.nix { inherit blood blood-cc blood-packages; };
    in
    {
      packages.${system} = {
        default = rex-blood;
        inherit rex-blood blood;
        # Blood's own terminal: the window toolkit without any of our code.
        bterm = pkgs.callPackage ./nix/bterm.nix { inherit blood blood-cc; };
      };

      apps.${system}.vendor = {
        type = "app";
        program = pkgs.lib.getExe (pkgs.callPackage ./nix/vendor.nix { inherit blood blood-packages; });
        meta.description = "Copy the pinned Blood packages, with our patches, into std/ and pkg/";
      };

      devShells.${system}.default = pkgs.mkShellNoCC {
        packages = [
          blood-cc
          blood
        ];
        env.BLOOD_CC = "${blood-cc}/bin/clang";
      };

      checks.${system} = import ./nix/checks.nix {
        inherit pkgs rex-blood home-manager;
        homeModule = self.homeModules.default;
      };

      homeModules.default = import ./nix/home-module.nix self;

      # Always this flake's own build, because rex.native fits one version of libghostty-vt.
      overlays.default = final: _: {
        inherit (self.packages.${final.stdenv.hostPlatform.system}) rex-blood;
      };
    };
}
