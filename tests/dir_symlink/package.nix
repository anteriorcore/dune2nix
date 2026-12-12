{ dune2nix }:

# Regression test for a dependency source containing directory symlink (ocamlbuild)
dune2nix.mkDuneProject {
  src = ./.;
  duneSeparateDeps = true;
  duneTreeshakeDeps = true;
}
