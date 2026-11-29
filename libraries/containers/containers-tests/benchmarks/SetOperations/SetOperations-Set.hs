module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Set as C
import SetOperations

import Utils.Random (shuffle)

main :: IO ()
main = benchmark (fromList . shuffle) True
  [ ("union", C.union)
  , ("difference", C.difference)
  , ("intersection", C.intersection)
  , ("symmetricDifference", C.symmetricDifference)
  ]
