{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE Safe #-}
module UnsafeInfered03 where

import Data.Int (Int)

import safe UnsafeInfered03_A

g :: Int
g = f

