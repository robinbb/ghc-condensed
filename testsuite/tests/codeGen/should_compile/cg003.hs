module Test where

import Prelude (fromRational, negate)

import Data.Int (Int)
import Prelude (Double, Num((-)), RealFrac(round))

-- !!! caused compiler to generate bogus HC code, fixed in
-- basicTypes/Literal.lhs rev. 1.36.

f :: Double -> Int
f x = round (x - (-5.0))
