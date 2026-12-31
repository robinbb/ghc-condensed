module Main
  ( main
  ) where

import Prelude

import MyInteger (MyInteger (MyInteger), toMyInteger)

main :: IO ()
main = do
  let (MyInteger i) = (id . toMyInteger) (41 :: Integer)
  print i
