# dune2nix

Turn [Dune](https://dune.build)-based OCaml projects into
[Nix](https://nixos.org) derivations.

`dune2nix` parses Dune's lockfiles fully at Nix eval time, which gives us: no
codegen, no
[Import From Derivation (IFD)](https://nix.dev/manual/nix/2.26/language/import-from-derivation),
no hardcoded hash.

## Quickstart

Have Nix installed, with [flakes](https://wiki.nixos.org/wiki/Flakes) enabled?

```
$ mkdir my-project

$ cd my-project

$ nix flake -t github:anteriorcore/dune2nix
```

And follow the instructions as printed.

## Code

The flake template copies the demo project to a fresh directory for you. The
full project is in [`./demo`](./demo).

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
```

## Copyright & License

`dune2nix` is authored by Anterior, based in NYC, USA.

We’re hiring! If you got this far, e-mail us at hiring+oss@anterior.com and
mention this project.

The code is available under the GPLv3 license (not later).

See the [LICENSE](./LICENSE) file.
