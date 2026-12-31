{-# LANGUAGE StaticPointers #-}
module T9878 where

import Prelude

import GHC.StaticPtr

f = deRefStaticPtr (static True)
