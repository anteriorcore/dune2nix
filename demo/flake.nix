{
  inputs = {
    dune2nix = {
      url = "github:anteriorcore/dune2nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixpkgs.url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.zst";
  };
  outputs =
    { self, ... }@inputs:
    let
      eachSystem = inputs.nixpkgs.lib.genAttrs [
        "aarch64-darwin"
        "aarch64-linux"
        "x86_64-linux"
      ];
    in
    {
      packages = eachSystem (
        system:
        let
          pkgs = import inputs.nixpkgs {
            inherit system;
            overlays = [
              # Dune package management is under active development, and we
              # often submit patches upstream. This overlay provides a Dune with
              # critical patches backported. dune2nix works without it, but we
              # highly recommend applying it.
              inputs.dune2nix.overlays.dune
            ];
          };
          dune2nix = pkgs.callPackage inputs.dune2nix.lib.dune2nix {
            overrides = _final: _prev: {
              # You may apply your overlays to the dune2nix scope here
            };
          };
        in
        {
          default = dune2nix.mkDuneProject {
            src = ./.;

            doInstallCheck = true;
            installCheckPhase = ''
              $out/bin/demo | grep -q "🐫"
            '';

            duneSeparateDeps = true;
            duneTreeshakeDeps = true;
          };
        }
      );
      devShells = eachSystem (system: {
        # For a normal nix derivation, you’d want to just put the final
        # derivation (‘packages.xxx.default’) here, but with dune2nix that ends
        # up building all dependencies just to enter your devshell.  Usually,
        # that’s not what you want; instead you want the tools to build those
        # dependencies yourself.  This is how you do that:
        default = self.packages.${system}.default.duneDeps;
      });
    };
}
