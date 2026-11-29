module Main where

import Data.Bool (Bool(True))
import System.IO (IO)

import Data.IntMap as C
import SetOperations

main :: IO ()
main = benchmark (\xs -> fromList [(x, x) | x <- xs]) True
  [ ("union", C.union)
  , ("difference", C.difference)
  , ("intersection", C.intersection)
  , ("symmetricDifference", C.symmetricDifference)
  ]
