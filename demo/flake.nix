{
  inputs = {
    dune2nix = {
      url = "github:anteriorcore/dune2nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
  };
  outputs =
    inputs:
    let
      eachSystem = inputs.nixpkgs.lib.genAttrs [
        "aarch64-darwin"
        "aarch64-linux"
        "x86_64-linux"
      ];
    in
    {
      legacyPackages = eachSystem (
        system:
        let
          pkgs = inputs.nixpkgs.legacyPackages.${system};

          dune2nix = pkgs.callPackage inputs.dune2nix.lib.dune2nix {
            # This package provides Dune with upstream fixes backported that
            # haven't made it into a release yet. dune2nix is tested against
            # this version, so we highly recommend using it.
            inherit (inputs.dune2nix.packages.${system}) dune;
            overrides = _final: _prev: {
              # Optionally, override packages in the dune2nix scope here.
            };
          };
        in
        {
          demo = dune2nix.mkDuneProject {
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
    };
}
