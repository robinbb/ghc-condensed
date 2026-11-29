{-# LANGUAGE UnboxedTuples #-}

module ShouldCompile where

import Data.Int (Int)

f x = (# x, x #) :: (# Int, Int #)
