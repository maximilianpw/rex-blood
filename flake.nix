{
  description = "rex-blood: an unofficial desktop client for Rex, written in Blood";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/cdaea047fcab9e534ffff5011e32872ec500665d";
    # Only `nix flake check` uses it, to try the Home Manager module.
    home-manager = {
      url = "github:nix-community/home-manager/46141248e1f027240150fe3c140c25ec66523efa";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    self,
    nixpkgs,
    home-manager,
  }: let
    inherit (nixpkgs) lib;
    systems = ["x86_64-linux" "aarch64-darwin"];
    for = system:
      import ./nix/outputs.nix {
        inherit home-manager;
        pkgs = nixpkgs.legacyPackages.${system};
        homeModule = self.homeModules.default;
      };
    each = output: lib.genAttrs systems (system: (for system).${output});
  in {
    packages = each "packages";
    formatter = each "formatter";
    apps = each "apps";
    devShells = each "devShells";
    checks = each "checks";

    homeModules.default = import ./nix/home-module.nix self;
  };
}
