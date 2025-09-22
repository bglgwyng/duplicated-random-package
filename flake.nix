{
  description = "Description for the project";

  inputs = {
    flake-parts.url = "github:hercules-ci/flake-parts";
    # `nix run` returns only 1 version of `random` package 
    # nixpkgs.url = "github:NixOS/nixpkgs?rev=7479392276eede7c7cb89abf1693e8ef9ae5aebd";
    # `nix run` returns 2 versions of `random` package
    nixpkgs.url = "github:NixOS/nixpkgs?rev=34c51b70fbe2fa69e368268d04413feb6d9cc996";

    nix-x-cabal.url = "github:bglgwyng/nix-x-cabal";



    haskell-hackage-org-index = {
      url = "file+https://hackage.haskell.org/01-index.tar.gz";
      flake = false;
    };
    haskell-hackage-org-root = {
      url = "file+https://hackage.haskell.org/root.json";
      flake = false;
    };


  };

  outputs = inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [
        inputs.nix-x-cabal.flakeModule
      ];
      systems = [ "x86_64-linux" "aarch64-linux" "aarch64-darwin" "x86_64-darwin" ];
      perSystem = { config, self', inputs', pkgs, system, ... }:
        let
          #  haskellPackages = pkgs.haskell.packages.ghc9101; 
          haskellPackages = pkgs.haskellPackages;
        in
        {
          # Per-system attributes can be defined here. The self' and inputs'
          # module parameters provide easy access to attributes of the same
          # system.
          _module.args.pkgs = import inputs.nixpkgs {
            inherit system;
            overlays = [
              (_: _: { testu01 = null; })
            ];
          };

          cabal-projects.default = {
            root = ./example;
            haskellPackages = pkgs.haskell.packages.ghc9101;
            repositories = {
              "hackage.haskell.org" = {
                url = "http://hackage.haskell.org/";
                index = inputs.haskell-hackage-org-index;
                root = inputs.haskell-hackage-org-root;
              };
            };
            packages-overlays = [
              (_: super: {
                operational = pkgs.haskell.lib.dontHaddock super.operational;
              })
            ];
          };
          apps.default = {
            type = "app";
            program = pkgs.writeShellScriptBin "check-random-package-duplication" ''
              ${config.cabal-projects.default.ghc}/bin/ghc-pkg list | grep random
            '';
          };
        };
      flake = {
        # The usual flake attributes can be defined here, including system-
        # agnostic ones like nixosModule and system-enumerating ones, although
        # those are more easily expressed in perSystem.

      };
    };
}
