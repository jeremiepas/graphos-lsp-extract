{-# LANGUAGE OverloadedStrings #-}
-- | Session settings of the LSP client: when call hierarchy requests are
-- sent and the default session limits. Applications that read these from a
-- configuration file (Graphos does) parse into these types.
module Graphos.LSP.Settings
  ( CallHierarchyMode(..)
  , callHierarchyModeFromText
  , defaultLSPTimeoutSeconds
  , defaultCallHierarchyMaxSymbols
  ) where

import Data.Text (Text)

-- | When call hierarchy requests are sent (see the lsp-edge-extraction spec).
data CallHierarchyMode
  = CallHierarchyAuto  -- ^ only when the server advertised @callHierarchyProvider@
  | CallHierarchyOn    -- ^ regardless of the advertised capability, until MethodNotFound
  | CallHierarchyOff   -- ^ never
  deriving (Eq, Show)

-- | Parse the @call_hierarchy@ value; 'Nothing' for an unknown value.
callHierarchyModeFromText :: Text -> Maybe CallHierarchyMode
callHierarchyModeFromText t = case t of
  "auto" -> Just CallHierarchyAuto
  "on"   -> Just CallHierarchyOn
  "off"  -> Just CallHierarchyOff
  _      -> Nothing

-- | Default initialize timeout, in seconds.
defaultLSPTimeoutSeconds :: Int
defaultLSPTimeoutSeconds = 300

-- | Default number of symbols per file asked for incoming calls: 0, every
-- symbol. A cap leaves the incoming calls of the other symbols out of the
-- graph (each file is cut after its first symbols in kind-priority order);
-- the session's coverage line reports it. Each asked symbol costs two
-- requests, each bounded by a 5 s timeout. Up to 0.2.0.0 the default was 5.
defaultCallHierarchyMaxSymbols :: Int
defaultCallHierarchyMaxSymbols = 0
