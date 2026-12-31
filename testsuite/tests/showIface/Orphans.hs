{-# OPTIONS_GHC -O #-}
-- Rules are ignored without -O

module Orphans where

import Prelude
import OrphansLib (g)

import GHC.Exts (IsList(..))

-- Some orphan things
instance IsList Bool where
  type Item Bool = Double
  fromList = undefined
  toList = undefined

{-# RULES "myrule1" g g = g #-}

-- And some non-orphan things
data X = X [Int]
instance IsList X where
  type Item X = Int
  fromList = undefined
  toList = undefined

f :: X -> X
f x = x
{-# NOINLINE f #-}
{-# RULES "myrule2" g f = f #-}
