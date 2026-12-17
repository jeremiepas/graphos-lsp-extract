# Changelog for graphos-lsp-extract

All notable changes to this package are documented in this file. The format
follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the
package follows the [Haskell PVP](https://pvp.haskell.org/).

## 0.2.0.0 — unreleased

### Changed (breaking)

- `extractViaLSP` returns an `LSPExtraction`: the file's `Extraction` and
  the `PendingReference`s of its `textDocument/references` answers. A
  reference no longer becomes an edge to a `<file>_ref_<line>` node that
  was never created; the caller resolves each pending reference to the node
  that holds its location once every file is extracted (OpenSpec change
  `lsp-extraction-edges` of Graphos, D2). The asked symbol's own
  declaration gives no pending reference.
- `extractReferences` returns `[PendingReference]`.

### Fixed

- Every LSP extraction has a `Module` node for its file, with the id the
  Graphos tree-sitter extractors give the same file (`moduleNodeId`). The
  file `contains` edges start at it, and only top-level symbols get one;
  they used to start at the bare file stem, an id no node carried.
- Nesting `contains` edges keep the parent on the stack: every child of a
  symbol gets its edge, not only the first one.

### Added

- `moduleNodeId`, `moduleNode`, `symbolNestingEdges`, `symbolParents`,
  `referencesToPending`, `LSPExtraction`, `PendingReference`.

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
