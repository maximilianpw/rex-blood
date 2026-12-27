# What flake.nix offers for one system.
{
  pkgs,
  home-manager,
  homeModule,
}: let
  blood = pkgs.callPackage ./blood.nix {};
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
  blood-cc =
    if pkgs.stdenv.hostPlatform.isDarwin
    then pkgs.callPackage ./blood-cc-darwin.nix {inherit libghostty-vt;}
    else pkgs.callPackage ./blood-cc.nix {inherit blood libghostty-vt;};
  blood-packages = pkgs.callPackage ./blood-packages.nix {inherit blood;};
  rex-blood = pkgs.callPackage ./package.nix {inherit blood blood-cc blood-packages;};
in {
  packages = {
    default = rex-blood;
    inherit rex-blood blood;
  };

  formatter = pkgs.alejandra;

  apps.vendor = {
    type = "app";
    program = pkgs.lib.getExe (pkgs.callPackage ./vendor.nix {inherit blood blood-packages;});
    meta.description = "Copy the pinned Blood packages, with our patches, into std/ and pkg/";
  };

  devShells.default = pkgs.mkShellNoCC {
    packages = [
      blood-cc
      blood
    ];
    env.BLOOD_CC = "${blood-cc}/bin/clang";
  };

  checks = import ./checks.nix {inherit pkgs rex-blood home-manager homeModule;};
}
