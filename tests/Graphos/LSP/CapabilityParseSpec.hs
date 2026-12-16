module Graphos.LSP.CapabilityParseSpec (spec) where

import Test.Hspec

import qualified Data.Aeson as Aeson
import qualified Data.ByteString.Lazy.Char8 as BL

import Graphos.LSP.CapabilityParse
import Graphos.LSP.Transport (serverInfoText)

-- | Decode a recorded JSON-RPC response.
response :: String -> Aeson.Value
response raw = case Aeson.eitherDecode (BL.pack raw) of
  Right v  -> v
  Left err -> error err

spec :: Spec
spec = describe "Graphos.LSP.CapabilityParse" $ do
  describe "parseServerInfo" $ do
    it "reads name and version" $ do
      let r = response "{\"jsonrpc\":\"2.0\",\"id\":1,\"result\":{\"capabilities\":{\"documentSymbolProvider\":true},\"serverInfo\":{\"name\":\"typescript-language-server\",\"version\":\"4.3.3\"}}}"
      parseServerInfo r `shouldBe` Just (ServerInfo "typescript-language-server" (Just "4.3.3"))
      serverInfoText (parseServerInfo r) `shouldBe` Just "typescript-language-server 4.3.3"

    it "reads a name without a version" $ do
      let r = response "{\"jsonrpc\":\"2.0\",\"id\":1,\"result\":{\"capabilities\":{},\"serverInfo\":{\"name\":\"pylsp\"}}}"
      parseServerInfo r `shouldBe` Just (ServerInfo "pylsp" Nothing)
      serverInfoText (parseServerInfo r) `shouldBe` Just "pylsp"

    it "is Nothing when the server sends no serverInfo" $ do
      let r = response "{\"jsonrpc\":\"2.0\",\"id\":1,\"result\":{\"capabilities\":{}}}"
      parseServerInfo r `shouldBe` Nothing
      serverInfoText (parseServerInfo r) `shouldBe` Nothing

    it "is Nothing when serverInfo has no string name" $
      parseServerInfo (response "{\"id\":1,\"result\":{\"capabilities\":{},\"serverInfo\":{\"version\":\"1\"}}}")
        `shouldBe` Nothing

  describe "parseServerCapabilities" $ do
    it "reads an empty capabilities object as no capability" $
      parseServerCapabilities (response "{\"id\":1,\"result\":{\"capabilities\":{},\"serverInfo\":{\"name\":\"x\"}}}")
        `shouldBe` defaultServerCapabilities

    it "is unchanged by a serverInfo next to the capabilities" $
      scpDocumentSymbolProvider (parseServerCapabilities (response "{\"id\":1,\"result\":{\"capabilities\":{\"documentSymbolProvider\":true},\"serverInfo\":{\"name\":\"x\"}}}"))
        `shouldBe` True
