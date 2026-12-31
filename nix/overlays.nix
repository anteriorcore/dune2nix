{ inputs, ... }: {
  # An optional overlay to fix issues with Dune, using the latest build from
  # upstream. It may break any packages that uses Dune: use with caution, no
  # guarantee that this works for you.
  flake.overlays.dune = (
    final: prev:
    let
      inherit (final.stdenv.hostPlatform) system;

      dune = prev.dune.overrideAttrs (old: {
        src = inputs.dune.outPath;
        version = "3.25.0";
        patches = (old.patches or [ ]) ++ [
          ../dune-treat-empty-patch-as-no-op.patch
          ../dune-pkg-subpath.patch
        ];
      });

      inherit (inputs.nixpkgs.legacyPackages.${system}) ocamlformat ocamlPackages;
    in
    {
      inherit dune;
      dune_3 = dune;

      # Pin OCaml packages that we don't want to rebuild here, because
      # ocamlPackages breaks after 3.20.2
      inherit ocamlformat;
      ocamlPackages = ocamlPackages // {
        inherit (ocamlPackages) ocaml-lsp;
      };
    }
  );
}
