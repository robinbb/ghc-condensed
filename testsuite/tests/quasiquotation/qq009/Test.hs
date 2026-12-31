{-# LANGUAGE QuasiQuotes #-}
module Test where

import Prelude

import QQ

f' = f . (+ 1)

[pq| foo |]         -- Expands to f :: Int -> Int
f x = x + 1
