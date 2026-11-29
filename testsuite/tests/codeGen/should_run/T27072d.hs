{-# LANGUAGE StaticPointers #-}
module T27072d where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.StaticPtr

f :: StaticPtr Int
f = static 1

g :: StaticPtr Int
g = static 2
