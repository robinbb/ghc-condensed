module A where

import Prelude  -- prelude-imports: no dump; list the names by hand

data T = A Int | B Float deriving Eq

f :: Double -> Double
f x = x + x
