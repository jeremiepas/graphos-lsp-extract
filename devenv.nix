{ pkgs, ... }:

# Development shell: GHC 9.10 + cabal + HLS + hspec-discover, the same
# toolchain as the Graphos repository (same nixpkgs pin in devenv.lock).
let
  hp = pkgs.haskell.packages.ghc910;
in
{
  languages.haskell.enable = true;
  languages.haskell.package = hp.ghc;
  languages.haskell.cabal.package = hp.cabal-install;
  languages.haskell.lsp.package = hp.haskell-language-server;

  packages = [
    hp.ghc
    hp.cabal-install
    hp.haskell-language-server
    hp.hspec-discover
    pkgs.zlib
    pkgs.pkg-config
  ];

  enterShell = ''
    echo "ghc:   $(ghc --numeric-version)"
    echo "cabal: $(cabal --numeric-version)"
  '';
}
