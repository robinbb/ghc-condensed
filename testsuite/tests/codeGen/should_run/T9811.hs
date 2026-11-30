module Main where

import Control.Monad ((>>))
import Prelude (fromInteger, fromRational)

import Data.Function (($))
import System.IO (print)
import Prelude (Double, Fractional((/)), Num((*), (-)))

main = do

  let
    -- A floating point value that squares to infinity (NB: DBL_MAX ≈ 1.8e308)
    big :: Double
    big = 1e200

  -- Should compute NaN, even with constant folding.
  print $ big * big - big * big

  -- Should compute Infinity, and not fromRational (toRational (1/0) / 2)).
  print $ (big * big) / 2
