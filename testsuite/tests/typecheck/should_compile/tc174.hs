{-# LANGUAGE UnboxedTuples #-}

module ShouldCompile where

import Prelude

f x = (# x, x #) :: (# Int, Int #)
