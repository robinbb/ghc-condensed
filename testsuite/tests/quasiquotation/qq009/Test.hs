{-# LANGUAGE QuasiQuotes #-}
module Test where

import Prelude (fromInteger)

import Data.Function ((.))
import Data.Int (Int)
import Prelude (Num((+)))

import QQ

f' = f . (+ 1)

[pq| foo |]         -- Expands to f :: Int -> Int
f x = x + 1
