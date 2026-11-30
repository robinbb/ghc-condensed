module Main
  ( main
  ) where

import Prelude (fromInteger)

import System.IO (IO, print)
import Prelude (Integer)

import MyInteger (MyInteger (MyInteger), toMyInteger)

main :: IO ()
main = do
  let (MyInteger i) = toMyInteger (41 :: Integer)
  print i

