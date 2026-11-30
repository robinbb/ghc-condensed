module Main (main) where

import Data.String (fromString)
import GHC.Records (getField)

import Prelude  -- prelude-imports: no dump; list the names by hand

import Test.Tasty

import Yamlet.Aeson.Test.Decode
import Yamlet.Aeson.Test.Encode
import Yamlet.Aeson.Test.RoundTrip

main :: IO ()
main =
  defaultMain $
    testGroup
      "yamlet-aeson"
      [ decodeTests
      , encodeTests
      , roundTripTests
      ]
