-- A top-level binding named with an underscore is never reported, but it
-- does not make what it mentions used: nothing references _check, so f,
-- which only _check mentions, is unused, and g, which only f mentions,
-- is unused too.
module UnderscoreUses1 (h) where

import Prelude (Int, (+), fromInteger)

h :: Int -> Int
h x = x + 1

_check :: Int -> Int
_check = f

f :: Int -> Int
f = g

g :: Int -> Int
g x = x + 2
