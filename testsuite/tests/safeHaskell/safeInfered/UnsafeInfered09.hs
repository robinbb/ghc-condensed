{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE Safe #-}
module UnsafeInfered09 where

import Data.Int (Int)

import safe UnsafeInfered09_A

h :: Int
h = g

