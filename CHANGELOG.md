# Changelog for graphos-lsp-extract

All notable changes to this package are documented in this file. The format
follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the
package follows the [Haskell PVP](https://pvp.haskell.org/).

## 0.1.1.0 — 2026-12-14

### Added

- `Graphos.LSP.ServerMap.normaliseCobolExtension` is exported (it was a
  private helper of `Graphos.LSP.Extraction`), so Graphos uses this single
  definition instead of keeping its own copy.

## 0.1.0.0 — 2026-12-14

### Added

- First release, extracted from the Graphos repository (OpenSpec change
  `extract-haskell-libs`). Behaviour is identical to the Graphos modules it
  replaces; only the module names changed.
