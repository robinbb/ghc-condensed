{-# LANGUAGE StaticPointers #-}
module T20150 where

import Prelude

import GHC.StaticPtr

foo :: StaticPtr Int
foo = static 0


