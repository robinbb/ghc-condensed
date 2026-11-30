module Yamlet.Test.Encode (encodeTests) where

import Data.String (fromString)
import GHC.Records (getField)

import Prelude  -- prelude-imports: no dump; list the names by hand

import Test.Tasty

import Yamlet.Test.Encode.Comments
import Yamlet.Test.Encode.Properties
import Yamlet.Test.Encode.Values

encodeTests :: TestTree
encodeTests =
  testGroup
    "encode"
    [ valueTests
    , commentTests
    , propertyTests
    ]
