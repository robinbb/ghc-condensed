{-# LANGUAGE MultiWayIf #-}

module Main where

import Prelude

table  = [(1, "one"), (100, "hundred")]

f t x = if | l <- length t, l > 2, l < 5 -> "length is 3 or 4"
           | Just y <- lookup x t -> y
           | null t -> "empty"
           | otherwise -> error "f: no guard matched"

main = do
  print $ [ f table 1   == "one"
          , f table 100 == "hundred"
          , f [] 1      == "empty"
          , f [undefined, undefined, undefined] (undefined :: Bool) ==
              "length is 3 or 4"
          , f ((0, "zero") : table) 100 == "length is 3 or 4"
          ]

