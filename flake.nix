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
      blood = pkgs.callPackage blood-recipe.outPath { };
      blood-cc = pkgs.callPackage ./nix/blood-cc.nix { inherit blood; };
      rex-blood = pkgs.callPackage ./nix/package.nix { inherit blood blood-cc; };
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
        program = pkgs.lib.getExe (pkgs.callPackage ./nix/vendor.nix { inherit blood; });
        meta.description = "Copy the pinned Blood packages into std/ and pkg/";
      };

      devShells.${system}.default = pkgs.mkShellNoCC {
        packages = [
          blood-cc
          blood
        ];
        env.BLOOD_CC = "${blood-cc}/bin/clang";
      };
    };
}
