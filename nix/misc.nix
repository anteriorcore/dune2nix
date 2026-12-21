# Kitchen sink for project internal stuffs

{ inputs, self, ... }: {
  flake.templates.default = {
    path = ../demo;
    description = "A relatively fat dune2nix demo for most needs";
    welcomeText = ''
      Some things for you to try:

        $ nix build -L

        $ nix flake check -L

        $ nix develop

        $ dune build

        $ dune runtest
    '';
  };
  perSystem =
    {
      system,
      config,
      pkgs,
      lib,
      inputs',
      ...
    }:
    let
      dune2nix = pkgs.callPackage self.lib.dune2nix { };
      scope = lib.makeScope pkgs.newScope (self: {
        inherit dune2nix;
      });
    in
    {
      _module.args.pkgs = import inputs.nixpkgs {
        inherit system;
        overlays = [ self.overlays.dune ];
      };

      packages = { inherit (inputs'.tools.packages) nix-flake-check-changed nix-grep-to-build; };

      legacyPackages.tests = lib.filterAttrs (_: lib.isDerivation) (
        lib.packagesFromDirectoryRecursive {
          inherit (scope) newScope callPackage;
          directory = ../tests;
        }
      );

      checks =
        let
          # Build all tests as a check.
          builds = builtins.listToAttrs (
            lib.mapAttrsToListRecursiveCond (_: v: !(lib.isDerivation v)) (
              p: lib.nameValuePair "build-${(lib.concatStringsSep "/" p)}"
            ) config.legacyPackages.tests
          );

          failures = lib.runTests {
            "test basic meta main program" = {
              expr = config.legacyPackages.tests.no_deps.meta.mainProgram;
              expected = "no_deps";
            };
            "test passthru not overridden" = {
              expr =
                (dune2nix.mkDuneProject {
                  src = ../tests/no_deps;
                  passthru.foo = 123;
                  duneSeparateDeps = true;
                }).foo or null;
              expected = 123;
            };
          };
        in
        builds
        // {
          unit-tests = pkgs.runCommand "unit-tests" { failed = failures != [ ]; } ''
            if [[ -n "$failed" ]]; then
              >&2 echo "${lib.generators.toPretty { } failures}"
              exit 1
            fi
            touch $out
          '';
        };
    };
}
