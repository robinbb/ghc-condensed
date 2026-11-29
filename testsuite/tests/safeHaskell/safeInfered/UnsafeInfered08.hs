{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE Safe #-}
module UnsafeInfered08 where

import Data.Int (Int)

import safe UnsafeInfered08_A

f :: Int
f = g

