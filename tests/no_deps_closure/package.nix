{ dune2nix, zstd }:

dune2nix.mkDuneProject (finalAttrs: {
  src = ./.;
  duneSeparateDeps = true;
  duneTreeshakeDeps = true;
  buildInputs = [ zstd ]; # compiler-libs.common requires zstd
  disallowedReferences = [ finalAttrs.passthru.duneDeps ];
  # some builds produce artifacts that end up outside of nix's default
  # stripDebugList (e.g. $out/.binaries), causing fixupPhase to leave
  # unstripped linker and debug metadata (such as N_OSO on darwin), retaining
  # duneDeps refs in the final closure.  Check that this is not a problem by
  # copying output to an arbitrary out path.
  postInstall = ''
    mkdir -p "$out/foo"
    cp "$out/bin/no_deps_closure" "$out/foo/no_deps_closure"
  '';
})
