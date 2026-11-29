{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE Safe #-}
module SafeInfered02 where

import Data.Int (Int)

import safe SafeInfered02_A

g :: Int
g = f

