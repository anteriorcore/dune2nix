# dune2nix

Turn [Dune](https://dune.build)-based OCaml projects into
[Nix](https://nixos.org) derivations.

`dune2nix` parses Dune's lockfiles fully at Nix eval time, which gives us: no
codegen, no
[Import From Derivation (IFD)](https://nix.dev/manual/nix/2.26/language/import-from-derivation),
no hardcoded hash.

## Usage

Here is a minimal [Nix flake](https://wiki.nixos.org/wiki/Flakes) that uses
`dune2nix` to build a Dune project. The full project is in [`./demo`](./demo).

<!-- `$ cat demo/flake.nix` as nix -->

```nix
{
  inputs = {
    dune2nix = {
      url = "github:anteriorcore/dune2nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixpkgs.url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.zst";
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
      packages = eachSystem (
        system:
        let
          pkgs = inputs.nixpkgs.legacyPackages.${system};

          dune2nix = pkgs.callPackage inputs.dune2nix.lib.dune2nix {
            overrides = _final: _prev: {
              # Optionally, override packages in the dune2nix scope here.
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

      devShells = eachSystem (
        system:
        let
          pkgs = inputs.nixpkgs.legacyPackages.${system};
        in
        {
          default = pkgs.mkShell {
            packages = [
              # Dune with upstream fixes backported that haven't made it into a
              # release yet. By default dune2nix uses this for build, so make sure
              # to use this for local development, too.
              inputs.dune2nix.packages.${system}.dune
            ];
          };
        }
      );
    };
}
```

## Copyright & License

`dune2nix` is authored by Anterior, based in NYC, USA.

We’re hiring! If you got this far, e-mail us at hiring+oss@anterior.com and
mention this project.

The code is available under the GPLv3 license (not later).

See the [LICENSE](./LICENSE) file.
