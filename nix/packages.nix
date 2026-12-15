{ inputs, ... }: {
  perSystem = { pkgs, ... }: {
    packages = {
      # Dune built from upstream with fixes backported
      dune = pkgs.dune.overrideAttrs (
        final: old: {
          src = inputs.dune.outPath;
          version = "3.25.0";
          patches = (old.patches or [ ]) ++ [ ../dune-treat-empty-patch-as-no-op.patch ];
        }
      );
    };
  };
}
