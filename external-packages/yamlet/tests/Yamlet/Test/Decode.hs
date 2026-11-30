module Yamlet.Test.Decode (decodeTests) where

import Data.String (fromString)
import GHC.Records (getField)

import Prelude  -- prelude-imports: no dump; list the names by hand

import Test.Tasty

import Yamlet.Test.Decode.Errors
import Yamlet.Test.Decode.Input
import Yamlet.Test.Decode.Limits
import Yamlet.Test.Decode.Scalars
import Yamlet.Test.Decode.SyntaxErrors
import Yamlet.Test.Decode.Values

decodeTests :: TestTree
decodeTests =
  testGroup
    "decode"
    [ scalarTests
    , valueTests
    , inputTests
    , limitTests
    , syntaxErrorTests
    , errorTests
    ]
