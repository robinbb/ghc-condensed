module Main where

import Prelude (fromInteger)

import Data.Bool (Bool(False), otherwise)
import Data.Ord (Ord((<), (>)))
import Data.Word (Word)
import System.IO (IO, print)
import Prelude (Num((-)), undefined)

import Debug.Trace

main :: IO ()
main = print (alg 3 1)

alg :: Word -> Word -> Word
alg a b
  | traceShow (a, b) False = undefined
  | c < b = alg b c
  | c > b = alg c b
  | otherwise = c
  where
    c = a - b
