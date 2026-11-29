{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE Safe #-}
-- | Basic test to see if no safe infer flag works
module UnsafeInfered10 where

import Data.Int (Int)

import UnsafeInfered10_A

g :: Int
g = f

