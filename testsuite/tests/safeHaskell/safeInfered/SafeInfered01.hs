{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE Safe #-}
module SafeInfered01 where

import Data.Int (Int)

import safe SafeInfered01_A

g :: Int
g = f

