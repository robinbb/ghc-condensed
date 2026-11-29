{-# LANGUAGE StaticPointers #-}
module T9878 where

import Data.Bool (Bool(True))

import GHC.StaticPtr

f = deRefStaticPtr (static True)
