{-# LANGUAGE UnboxedTuples #-}

module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

h :: Int -> (# Int, Int #)
h x = (# x,x #)

foo x = case h x of
          ~(# p, _q #) -> p
