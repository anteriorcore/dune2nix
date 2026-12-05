{ inputs, ... }: {
  # An optional overlay to fix issues with Dune, using the latest build from
  # upstream. It may break any packages that uses Dune: use with caution, no
  # guarantee that this works for you.
  flake.overlays.dune = (
    final: prev:
    let
      inherit (final.stdenv.hostPlatform) system;

      dune = inputs.dune.packages.${system}.dune.overrideAttrs (old: {
        # Since https://github.com/ocaml/dune/pull/14074 eval of dune is
        # extremely slow (~1 order of magnitude by now), and escapes the cache.
        # We don’t need their source filter here, just build from the full repo.
        src = inputs.dune.outPath;
        patches = (old.patches or [ ]) ++ [ ../dune-checksum-sha256.patch ];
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
