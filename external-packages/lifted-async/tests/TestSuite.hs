module Main where
import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Tasty (defaultMain, testGroup)

import Test.Async.IO
import Test.Async.State
import Test.Async.Reader

main :: IO ()
main = defaultMain $ testGroup "lifted-async test suite"
  [ ioTestGroup
  , stateTestGroup
  , readerTestGroup
  ]
