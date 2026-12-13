{ dune2nix }:

dune2nix.mkDuneWorkspace {
  name = "workspace";
  src = ./.;

  # Regression test for #92: runtest must also disable pkg in separate deps mode
  doCheck = true;

  duneSeparateDeps = true;
  duneTreeshakeDeps = true;
}
