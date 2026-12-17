{-# LANGUAGE OverloadedStrings #-}
-- | Call hierarchy coverage (Graphos OpenSpec change lsp-call-hierarchy-coverage):
-- the default cap, the session counters and the coverage line.
module Graphos.LSP.CoverageSpec (spec) where

import Control.Concurrent.MVar (newMVar)
import Control.Exception (bracket)
import Control.Monad (void)
import Data.IORef (newIORef)
import Data.List (isInfixOf)
import Data.Text (Text)
import System.Process (createProcess, proc, terminateProcess, waitForProcess, StdStream(CreatePipe), std_in, std_out, std_err)
import Test.Hspec

import Graphos.LSP.Coverage
import Graphos.LSP.Extraction (extractCallHierarchy)
import Graphos.LSP.Protocol (DocumentSymbolResult(..), Position(..), Range(..), ServerCapabilities(..))
import Graphos.LSP.Settings (CallHierarchyMode(..), defaultCallHierarchyMaxSymbols)
import Graphos.LSP.Transport
  ( LSPClient(..), LSPClientConfig(..), defaultLSPConfig, callHierarchyCoverage )

-- | A client whose server never answers: @sleep@ reads nothing and writes
-- nothing, so every request runs into its 5 s timeout.
withSilentServer :: Int -> (LSPClient -> IO a) -> IO a
withSilentServer cap act =
  bracket start stop (\(client, _) -> act client)
  where
    start = do
      (Just inh, Just outh, Just errh, ph) <- createProcess (proc "sleep" ["120"])
        { std_in = CreatePipe, std_out = CreatePipe, std_err = CreatePipe }
      idVar <- newMVar 10
      connected <- newIORef True
      disabled <- newIORef False
      coverage <- newIORef emptyCoverageCounts
      let cfg = (defaultLSPConfig "/work/p")
            { lspCommand = "silent-server", lspSessionCallHierarchy = CallHierarchyAuto
            , lspSessionMaxSymbols = cap }
      pure ( LSPClient
               { lspHandle = ph, lspStdin = inh, lspStdout = outh, lspStderr = errh
               , lspConfig = cfg, lspMessageId = idVar
               , lspServerCaps = ServerCapabilities True True True False False
               , lspServerInfo = Nothing
               , lspConnected = connected, lspCallHierarchyDisabled = disabled
               , lspCoverage = coverage }
           , ph )
    stop (_, ph) = terminateProcess ph >> void (waitForProcess ph)

fn :: Text -> Int -> DocumentSymbolResult
fn name line = DocumentSymbolResult
  { dsrName = name, dsrKind = 12
  , dsrRange = Range (Position line 0) (Position (line + 2) 1)
  , dsrSelectionRange = Range (Position line 9) (Position line 12), dsrChildren = [] }

threeSymbols :: [DocumentSymbolResult]
threeSymbols = [fn "a" 0, fn "b" 4, fn "c" 8]

spec :: Spec
spec = do
  describe "defaultCallHierarchyMaxSymbols (1.1)" $
    it "is 0, every symbol" $
      defaultCallHierarchyMaxSymbols `shouldBe` 0

  describe "session counters (1.2)" $ do
    it "counts 3 timeouts for 3 symbols when the server never answers" $
      withSilentServer 0 $ \client -> do
        es <- extractCallHierarchy client "/work/p/a.ts" threeSymbols
        es `shouldBe` []
        callHierarchyCoverage client `shouldReturn` CoverageCounts
          { ccSymbolsAsked = 3, ccFilesCut = 0, ccSymbolsNotAsked = 0, ccTimedOut = 3 }

    it "counts the file cut and the symbols the cap left out" $
      withSilentServer 2 $ \client -> do
        _ <- extractCallHierarchy client "/work/p/a.ts" threeSymbols
        callHierarchyCoverage client `shouldReturn` CoverageCounts
          { ccSymbolsAsked = 2, ccFilesCut = 1, ccSymbolsNotAsked = 1, ccTimedOut = 2 }

    it "counts nothing when call hierarchy is off" $
      withSilentServer 1 $ \client0 -> do
        let client = client0 { lspConfig = (lspConfig client0) { lspSessionCallHierarchy = CallHierarchyOff } }
        _ <- extractCallHierarchy client "/work/p/a.ts" threeSymbols
        callHierarchyCoverage client `shouldReturn` emptyCoverageCounts

  describe "callHierarchyCoverageLine (1.3)" $ do
    it "is INFO when no file was cut and no request timed out" $ do
      let (sev, line) = callHierarchyCoverageLine "typescript-language-server" ".ts"
                          (CoverageCounts 61 0 0 0)
      sev `shouldBe` CoverageInfo
      line `shouldSatisfy` ("61 symbols asked, 0 files cut, 0 symbols not asked, 0 requests timed out" `isInfixOf`)
      line `shouldNotSatisfy` ("call_hierarchy_max_symbols" `isInfixOf`)

    it "is WARN naming the option and the extension when the cap cut a file" $ do
      let (sev, line) = callHierarchyCoverageLine "typescript-language-server" ".ts"
                          (CoverageCounts 15 3 77 0)
      sev `shouldBe` CoverageWarn
      line `shouldSatisfy` ("3 files cut, 77 symbols not asked" `isInfixOf`)
      line `shouldSatisfy` ("call_hierarchy_max_symbols" `isInfixOf`)
      line `shouldSatisfy` ("\".ts\"" `isInfixOf`)

    it "is WARN on timeouts alone, without naming the cap" $ do
      let (sev, line) = callHierarchyCoverageLine "slow-server" ".py" (CoverageCounts 3 0 0 3)
      sev `shouldBe` CoverageWarn
      line `shouldSatisfy` ("3 requests timed out" `isInfixOf`)
      line `shouldNotSatisfy` ("call_hierarchy_max_symbols" `isInfixOf`)

  describe "addCoverageCounts" $
    it "adds the counters of two sessions" $
      addCoverageCounts (CoverageCounts 1 2 3 4) (CoverageCounts 10 20 30 40)
        `shouldBe` CoverageCounts 11 22 33 44
