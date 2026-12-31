
module SpecMultipleTys where

import Prelude

foo :: Num a => a -> a
foo x = 2 * ( x + 1 )

{-# SPECIALISE foo :: Float -> Float, Double -> Double #-}
