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

-- | Default number of symbols per file asked for incoming calls (0 = all).
defaultCallHierarchyMaxSymbols :: Int
defaultCallHierarchyMaxSymbols = 5
