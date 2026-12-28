{ dune2nix }:

dune2nix.mkDuneProject (self: {
  src = ./.;
  duneSeparateDeps = true;
  duneTreeshakeDeps = true;
  duneBuildFlags = self.duneDefaultBuildFlags ++ [
    "--profile"
    "release"
  ];
  doInstallCheck = true;
  installCheckPhase = ''
    result="$($out/bin/profile-release)"
    [[ "$result" == "release" ]]
  '';
})
