# graphos-lsp-extract

[![ci](https://github.com/jeremiepas/graphos-lsp-extract/actions/workflows/ci.yml/badge.svg)](https://github.com/jeremiepas/graphos-lsp-extract/actions/workflows/ci.yml)

LSP client for code-structure extraction.

A Language Server Protocol client built for one job: extracting the
structure of source code. It starts a language server over stdio,
negotiates capabilities, and turns `textDocument/documentSymbol`,
`textDocument/references`, call hierarchy and `workspace/symbol` answers
into [graphos-types](https://github.com/jeremiepas/graphos-types) nodes and
edges. Includes a map from file extensions to language ids and well-known
servers. Extracted from [Graphos](https://github.com/jeremiepas/Graphos).

## Modules

| Module | Contents |
| --- | --- |
| `Graphos.LSP.Client` | `LSPClient`, `LSPClientConfig`, `defaultLSPConfig`, `connectToLSP`, `disconnectLSP`, `extractDocumentSymbols`, `extractCallHierarchy`, `extractReferences`, `extractWorkspaceSymbols`, `parseServerCapabilities`, `findLSPServer`, `languageIdFromExt` |
| `Graphos.LSP.Transport` | JSON-RPC framing and the server process |
| `Graphos.LSP.Protocol` | LSP message types |
| `Graphos.LSP.CapabilityParse / Capabilities` | server capability parsing and probing |
| `Graphos.LSP.Extraction` | symbols, references and calls to nodes and edges |
| `Graphos.LSP.ServerMap` | extension to language id / server command, `normaliseCobolExtension` |
| `Graphos.LSP.Settings` | `CallHierarchyMode` and session defaults |

## Example

```haskell
import Graphos.LSP.Client

main :: IO ()
main = do
  r <- connectToLSP (defaultLSPConfig ".")
  case r of
    Left err -> print err
    Right client -> do
      syms <- extractDocumentSymbols client "src/Main.hs"
      print (length syms)
      disconnectLSP client
```

The client needs a language server on `PATH` (see `Graphos.LSP.ServerMap`).

## Using it

The package is not on Hackage yet. Depend on it from a `cabal.project`:

```cabal
source-repository-package
  type: git
  location: https://github.com/jeremiepas/graphos-lsp-extract.git
  tag: <commit or tag>
```

and add `graphos-lsp-extract` to your `build-depends`.

## Development

The dev shell is [devenv](https://devenv.sh) (GHC 9.10, cabal, HLS,
hspec-discover), the same toolchain as Graphos:

```console
devenv shell -- bash -c 'cabal build all --flag dev && cabal test all --flag dev'
```

`--flag dev` turns warnings into errors.

Until the packages are on Hackage, this repository's `cabal.project`
fetches `graphos-types` from GitHub with a
`source-repository-package` stanza pinned to a commit, so a fresh clone
builds on its own.

## Continuous integration

`.github/workflows/ci.yml` builds and tests every push and pull request on a
GitHub-hosted Ubuntu runner, with the toolchain from `devenv.nix`. Actions are
pinned to commit SHAs and the workflow token is read-only.

## Releasing to Hackage

Releases are manual; no workflow uploads anything. To publish a version:

1. Bump `version:` in `graphos-lsp-extract.cabal` and add a `CHANGELOG.md` entry.
2. For a package that depends on other `graphos-*` packages, publish those
   first and drop the `source-repository-package` stanzas from
   `cabal.project`.
3. `cabal check && cabal sdist`
4. `cabal upload dist-newstyle/sdist/graphos-lsp-extract-<version>.tar.gz` (candidate),
   check the candidate page, then `cabal upload --publish ...`.
5. `cabal haddock --haddock-for-hackage && cabal upload --documentation --publish dist-newstyle/graphos-lsp-extract-<version>-docs.tar.gz`
6. Tag the commit `v<version>` and push the tag.

Uploading needs the maintainer's Hackage credentials (`~/.config/cabal/config`
or `--token`); none are stored in this repository.

## License

MIT, see [LICENSE](LICENSE).
