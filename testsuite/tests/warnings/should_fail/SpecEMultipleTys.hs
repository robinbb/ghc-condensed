{-# LANGUAGE GADTs #-}

module SpecEMultipleTys where

import Prelude  -- prelude-imports: no dump; list the names by hand

bar :: Num a => a -> a -> a
bar x y = 2 * ( x + y )

-- The "specialise expression" syntax doesn't support multiple type ascriptions.
{-# SPECIALISE bar 3 :: Float -> Float, Double -> Double #-}
