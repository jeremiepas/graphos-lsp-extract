module Graphos.LSP.ServerMapSpec (spec) where

import Test.Hspec

import Graphos.LSP.ServerMap (normaliseCobolExtension)

spec :: Spec
spec = describe "normaliseCobolExtension" $
  it "lower-cases COBOL extensions only" $
    map normaliseCobolExtension [".CBL", ".Cob", ".cpy", ".C", ".PY"]
      `shouldBe` [".cbl", ".cob", ".cpy", ".C", ".PY"]
