# Changelog for graphos-lsp-extract

All notable changes to this package are documented in this file. The format
follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the
package follows the [Haskell PVP](https://pvp.haskell.org/).

## 0.2.2.0 — unreleased

### Added

- `Graphos.LSP.Protocol.ServerInfo` (`serverInfoName`, `serverInfoVersion`) and
  `Graphos.LSP.CapabilityParse.parseServerInfo`, which reads the optional
  `serverInfo` of an `initialize` result (`Nothing` when the server sent
  none). `LSPClient` has a `lspServerInfo` field set at connect time, and
  `serverInfoText` renders it as `name version` for log lines; connect logs
  `[lsp] Server: name version` when the server names itself. Code that builds
  an `LSPClient` record by hand must set the new field. Lets an application
  say which server answered when it refuses a session (Graphos OpenSpec change
  `lsp-unusable-server`).

## 0.2.1.0 — unreleased

### Changed

- `defaultCallHierarchyMaxSymbols` is 0 (every symbol) instead of 5. A cap of
  5 asked incoming calls for the first five symbols of a file only, and a
  30-method port got the callers of 5 of its methods (Graphos OpenSpec change
  `lsp-call-hierarchy-coverage`, D1). Set the cap to 5 to keep the old cost.

### Added

- `Graphos.LSP.Coverage`: `CoverageCounts` (symbols asked, files cut by the
  cap, symbols not asked, timed-out requests), `CoverageSeverity`,
  `emptyCoverageCounts`, `addCoverageCounts` and `callHierarchyCoverageLine`,
  the INFO or WARN line an application prints when a session ends.
- `LSPClient` has a `lspCoverage` counter, updated by the call hierarchy
  extraction; `callHierarchyCoverage` reads it (also re-exported from
  `Graphos.LSP.Client` with the `Graphos.LSP.Coverage` API). Code that
  builds an `LSPClient` record by hand must set the new field.
- A `prepareCallHierarchy` or `callHierarchy/incomingCalls` request that
  times out (5 s) is counted; it still gives no edge and is not retried.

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
