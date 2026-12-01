module A where

import Prelude  -- prelude-imports: no dump; list the names by hand

data T = A Int | B Float deriving Eq

f :: Int -> Int
f x = x + 3
