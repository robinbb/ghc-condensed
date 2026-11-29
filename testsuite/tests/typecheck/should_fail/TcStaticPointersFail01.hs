{-# LANGUAGE StaticPointers   #-}

module StaticPointersFail01 where

import Data.Function (id)
import Data.Int (Int)

import GHC.StaticPtr

f0 :: StaticPtr Int
f0 = static g

g :: Int -> Int
g = id
