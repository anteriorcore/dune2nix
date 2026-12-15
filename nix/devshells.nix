{
  perSystem = { pkgs, self', ... }: {
    devshells.default = {
      name = "dune2nix";
      motd = ''
        Welcome to the dune2nix devshell!

        This provides all the system dependencies ("depexts" in opam terms)
        needed to build the tests.
      '';
      packages =
        with pkgs;
        [
          # LSPs
          nixd

          # Depexts

          # For ocaml-base-compiler
          clang
          libllvm
          gnumake

          # For janestreet/gel.
          # https://discuss.ocaml.org/t/issue-with-gel-prevents-install-of-jane-street-core-under-5-3-0/16909/5
          gnupatch
        ]
        ++ [ self'.packages.dune ];
    };
  };
}
