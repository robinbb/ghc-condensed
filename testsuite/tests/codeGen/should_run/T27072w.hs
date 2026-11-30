{-# LANGUAGE StaticPointers #-}
module T27072w where

import Prelude (fromInteger)

import Data.Int (Int)

import GHC.StaticPtr

f :: StaticPtr Int
f = static 1

g :: StaticPtr Int
g = static 2
