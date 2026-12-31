{-# LANGUAGE StaticPointers #-}
module T9878b where

import Prelude

import GHC.StaticPtr

f = deRefStaticPtr (static True)
