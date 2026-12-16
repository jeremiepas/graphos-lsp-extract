-- | Call hierarchy coverage of one LSP session: how many symbols were asked
-- for incoming calls, how many the @call_hierarchy_max_symbols@ cap left out
-- and how many requests timed out (Graphos OpenSpec change
-- @lsp-call-hierarchy-coverage@). The counters live in the 'LSPClient'; the
-- application prints 'callHierarchyCoverageLine' when the session ends.
module Graphos.LSP.Coverage
  ( CoverageCounts(..)
  , CoverageSeverity(..)
  , emptyCoverageCounts
  , addCoverageCounts
  , callHierarchyCoverageLine
  ) where

-- | Counters of one session (or of several sessions of one server command
-- added with 'addCoverageCounts', after a restart).
data CoverageCounts = CoverageCounts
  { ccSymbolsAsked    :: !Int  -- ^ symbols sent @prepareCallHierarchy@
  , ccFilesCut        :: !Int  -- ^ files with more symbols than the cap
  , ccSymbolsNotAsked :: !Int  -- ^ symbols the cap left out
  , ccTimedOut        :: !Int  -- ^ @prepareCallHierarchy@ or @incomingCalls@ requests that timed out
  } deriving (Eq, Show)

-- | Severity of the coverage line.
data CoverageSeverity = CoverageInfo | CoverageWarn
  deriving (Eq, Show)

emptyCoverageCounts :: CoverageCounts
emptyCoverageCounts = CoverageCounts 0 0 0 0

addCoverageCounts :: CoverageCounts -> CoverageCounts -> CoverageCounts
addCoverageCounts (CoverageCounts a b c d) (CoverageCounts a' b' c' d') =
  CoverageCounts (a + a') (b + b') (c + c') (d + d')

-- | The coverage line of a session, from the server command, the @lsp:@
-- extension whose options the session used, and the counters. INFO when no
-- file was cut and no request timed out, WARN otherwise; a WARN caused by
-- the cap names the option and the extension.
callHierarchyCoverageLine :: String -> String -> CoverageCounts -> (CoverageSeverity, String)
callHierarchyCoverageLine cmd ext c = (severity, line)
  where
    cut = ccFilesCut c > 0
    timedOut = ccTimedOut c > 0
    severity = if cut || timedOut then CoverageWarn else CoverageInfo
    line = "[lsp] " ++ cmd ++ " call hierarchy coverage: "
      ++ show (ccSymbolsAsked c) ++ " symbols asked, "
      ++ show (ccFilesCut c) ++ " files cut, "
      ++ show (ccSymbolsNotAsked c) ++ " symbols not asked, "
      ++ show (ccTimedOut c) ++ " requests timed out"
      ++ (if cut
            then "; incoming calls are missing for the symbols not asked: raise or remove "
                 ++ "call_hierarchy_max_symbols for " ++ show ext ++ " in graphos.yaml (0 = no cap)"
            else "")
      ++ (if timedOut
            then "; a timed-out request gives no edge"
            else "")
