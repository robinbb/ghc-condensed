module Main where

import Prelude (fromInteger, negate)

import Data.Function (($))
import Data.Int (Int)
import System.IO (IO, print)
import Prelude (Integer)

import Data.Bits

main :: IO ()
main = do
  print $ Data.Bits.shiftL (1 :: Integer) ((-1) :: Int)
