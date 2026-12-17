module Graphos.LSP.ExtractionSpec (spec) where

import Test.Hspec

import qualified Data.Aeson as Aeson
import qualified Data.Map.Strict as Map
import qualified Data.Set as Set
import Data.Maybe (fromMaybe)
import qualified Data.Text as T
import qualified Data.ByteString.Lazy.Char8 as BL

import Graphos.Types
import Graphos.Graph.DirHash (directoryHashOfFile)
import Data.Text.Short (toText)
import Graphos.LSP.Protocol (DocumentSymbolResult(..), Position(..), Range(..))
import Graphos.LSP.Extraction

sym :: T.Text -> Int -> (Int, Int) -> (Int, Int) -> DocumentSymbolResult
sym name kind (sl, sc) (el, ec) = DocumentSymbolResult
  { dsrName = name, dsrKind = kind
  , dsrRange = Range (Position sl sc) (Position el ec)
  , dsrSelectionRange = Range (Position sl sc) (Position sl (sc + T.length name))
  , dsrChildren = [] }

pairs :: FilePath -> [Edge] -> [(NodeId, NodeId)]
pairs _ es = [ (edgeSource e, edgeTarget e) | e <- es, edgeRelation e == Contains ]

nid :: FilePath -> T.Text -> NodeId
nid = makeNodeId

spec :: Spec
spec = do
  describe "symbolNestingEdges (lsp-extraction-edges 1.1)" $ do
    it "Every sibling gets its parent" $ do
      let fp = "src/o.ts"
          syms = [ sym "Outer" 5 (0, 0) (20, 1), sym "a" 6 (2, 2) (4, 3)
                 , sym "b" 6 (6, 2) (8, 3), sym "c" 6 (10, 2) (12, 3) ]
      pairs fp (symbolNestingEdges fp syms) `shouldMatchList`
        [ (nid fp "Outer", nid fp "a"), (nid fp "Outer", nid fp "b"), (nid fp "Outer", nid fp "c") ]

    it "gives a deeply nested symbol its innermost parent only" $ do
      let fp = "x.ts"
          syms = [ sym "A" 5 (0, 0) (30, 0), sym "B" 5 (1, 0) (10, 0), sym "b1" 6 (2, 0) (3, 0)
                 , sym "b2" 6 (4, 0) (5, 0), sym "C" 5 (12, 0) (20, 0), sym "c1" 6 (13, 0) (14, 0)
                 , sym "Top" 12 (31, 0) (33, 0) ]
      pairs fp (symbolNestingEdges fp syms) `shouldMatchList`
        [ (nid fp "A", nid fp "B"), (nid fp "B", nid fp "b1"), (nid fp "B", nid fp "b2")
        , (nid fp "A", nid fp "C"), (nid fp "C", nid fp "c1") ]

  describe "symbolTreeToEdges (lsp-extraction-edges 1.2)" $ do
    it "starts file edges at the Module node, for top-level symbols only" $ do
      let fp = "src/contracts/ports.ts"
          syms = [ sym "ThingRepository" 11 (0, 0) (31, 1)
                 , sym "find01" 6 (1, 2) (1, 40), sym "find02" 6 (2, 2) (2, 40)
                 , sym "helper" 12 (33, 0) (35, 1) ]
          es = symbolTreeToEdges fp syms
          m = moduleNodeId fp
      pairs fp es `shouldMatchList`
        [ (m, nid fp "ThingRepository"), (m, nid fp "helper")
        , (nid fp "ThingRepository", nid fp "find01"), (nid fp "ThingRepository", nid fp "find02") ]

    it "has every endpoint among the extraction's nodes" $ do
      let fp = "./src/a/b.ts"
          syms = [ sym "K" 5 (0, 0) (9, 0), sym "m" 6 (1, 0) (2, 0), sym "n" 6 (3, 0) (8, 0)
                 , sym "inner" 13 (4, 0) (5, 0), sym "f" 12 (10, 0) (12, 0) ]
          nodes = moduleNode fp 13 : symbolToNodes fp syms
          ids = Set.fromList (map nodeId nodes)
          es = symbolTreeToEdges fp syms
      length es `shouldBe` 5
      all (\e -> edgeSource e `Set.member` ids && edgeTarget e `Set.member` ids) es `shouldBe` True

    it "names the module node after the file, as tree-sitter does" $ do
      moduleNodeId "./src/db/thing-repository.ts"
        `shouldBe` (directoryHashOfFile "./src/db/thing-repository.ts" <> "_thing-repository_Module:thing-repository.ts")
      moduleNodeId "src/x.c" `shouldBe` (directoryHashOfFile "src/x.c" <> "_x.c_Module:x.c")
      moduleNodeId "bin/tool" `shouldBe` (directoryHashOfFile "bin/tool" <> "_tool._Module:tool")
      fmap toText (nodeKind (moduleNode "a.ts" 3)) `shouldBe` Just "Module"
      nodeLineEnd (moduleNode "a.ts" 3) `shouldBe` Just 2

  describe "referencesToPending (lsp-extraction-edges 1.3)" $
    it "turns a recorded textDocument/references response into pending references, without the declaration" $ do
      let root = "/work/p"
          given = "./src/contracts/ports.ts"
          callerPath = callerNodePath root given "/work/p/src/contracts/ports.ts"
          target = sym "findThingNumber07" 6 (7, 2) (7, 50)
          resp = fromMaybe (error "bad json") $ Aeson.decode $ BL.pack $ concat
            [ "{\"jsonrpc\":\"2.0\",\"id\":12,\"result\":["
            , "{\"uri\":\"file:///work/p/src/contracts/ports.ts\",\"range\":{\"start\":{\"line\":7,\"character\":2},\"end\":{\"line\":7,\"character\":19}}},"
            , "{\"uri\":\"file:///work/p/src/services/service.ts\",\"range\":{\"start\":{\"line\":27,\"character\":16},\"end\":{\"line\":27,\"character\":33}}},"
            , "{\"uri\":\"untitled:Untitled-1\",\"range\":{\"start\":{\"line\":1,\"character\":0},\"end\":{\"line\":1,\"character\":3}}},"
            , "{\"uri\":\"file:///work/p/node_modules/x/index.d.ts\",\"range\":{\"start\":{\"line\":3,\"character\":4},\"end\":{\"line\":3,\"character\":9}}}"
            , "]}" ]
      referencesToPending callerPath given target resp `shouldBe`
        [ PendingReference "./src/services/service.ts" 27 16 (nid given "findThingNumber07")
        , PendingReference "./node_modules/x/index.d.ts" 3 4 (nid given "findThingNumber07") ]

  describe "LSPExtraction" $
    it "carries an extraction and its pending references" $ do
      let x = LSPExtraction (extractionFromLists [] []) []
      Map.size (extractionNodes (lxExtraction x)) `shouldBe` 0
