{-# LANGUAGE TypeFamilies #-}
{-# OPTIONS_GHC -O #-}
-- Rules are ignored without -O

module Orphans where

import Data.Bool (Bool)
import OrphansLib (g)
import Data.Int (Int)
import Prelude (Double, undefined)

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
