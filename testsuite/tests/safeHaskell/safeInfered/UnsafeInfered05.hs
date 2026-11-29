{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE Safe #-}
module UnsafeInfered05 where

import Data.Int (Int)

import safe UnsafeInfered05_A

g :: Int
g = f

