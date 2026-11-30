module Main (main) where

import Data.String (fromString)
import GHC.Records (getField)

import Prelude  -- prelude-imports: no dump; list the names by hand

import Test.Tasty

import Yamlet.Test.Decode
import Yamlet.Test.Encode
import Yamlet.Test.Generic
import Yamlet.Test.Inspection
import Yamlet.Test.Render
import Yamlet.Test.TypeError
import Yamlet.Test.YamlTestSuite

main :: IO ()
main = do
  suite <- testSuiteTests
  defaultMain $
    testGroup
      "yamlet"
      [ decodeTests
      , encodeTests
      , genericTests
      , inspectionTests
      , renderTests
      , typeErrorTests
      , suite
      ]
