{ dune2nix }:

dune2nix.mkDuneWorkspace {
  name = "workspace";
  src = ./.;
  doCheck = true;
  duneSeparateDeps = true;
  duneTreeshakeDeps = true;
}
