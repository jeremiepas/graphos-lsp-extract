-- | LSP Client (re-export hub) — thin orchestrator that delegates to sub-modules.
-- Uses proper JSON-RPC over stdio protocol with Content-Length framing.
-- Shares one LSP connection per language server for efficiency.
module Graphos.LSP.Client
  ( -- * LSP Client
    LSPClient(..)
  , LSPClientConfig(..)
  , defaultLSPConfig

    -- * Lifecycle
  , connectToLSP
  , disconnectLSP
  , isServerConnected
  , serverExitStatus

    -- * Call hierarchy coverage
  , callHierarchyCoverage
  , CoverageCounts(..)
  , CoverageSeverity(..)
  , emptyCoverageCounts
  , addCoverageCounts
  , callHierarchyCoverageLine

    -- * Extraction via LSP
  , extractViaLSP
  , LSPExtraction(..)
  , PendingReference(..)
  , extractDocumentSymbols
  , extractCallHierarchy
  , extractReferences
  , extractWorkspaceSymbols
  , parseServerCapabilities
  , parseServerInfo
  , ServerInfo(..)
  , serverInfoText
  , workspaceSymbolsToDocumentSymbols
  , symbolToNodes
  , symbolTreeToEdges
  , symbolNestingEdges
  , moduleNodeId

    -- * Language server registry
  , findLSPServer
  , languageServerCommands
  , languageIdFromExt
  ) where

import Graphos.LSP.ServerMap
  ( languageServerCommands
  , findLSPServer
  , languageIdFromExt
  )
import Graphos.LSP.Transport
  ( LSPClient(..)
  , LSPClientConfig(..)
  , defaultLSPConfig
  , connectToLSP
  , disconnectLSP
  , isServerConnected
  , serverExitStatus
  , callHierarchyCoverage
  , serverInfoText
  )
import Graphos.LSP.Coverage
  ( CoverageCounts(..)
  , CoverageSeverity(..)
  , emptyCoverageCounts
  , addCoverageCounts
  , callHierarchyCoverageLine
  )
import Graphos.LSP.CapabilityParse
  ( parseServerCapabilities
  , parseServerInfo
  , ServerInfo(..)
  )
import Graphos.LSP.Extraction
  ( extractViaLSP
  , LSPExtraction(..)
  , PendingReference(..)
  , extractDocumentSymbols
  , extractCallHierarchy
  , extractReferences
  , extractWorkspaceSymbols
  , workspaceSymbolsToDocumentSymbols
  , symbolToNodes
  , symbolTreeToEdges
  , symbolNestingEdges
  , moduleNodeId
  )