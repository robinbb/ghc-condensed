{-# LANGUAGE Haskell2010 #-}
{-# OPTIONS_GHC -fwarn-unsafe #-}
{-# LANGUAGE Safe #-}
module SH_Overlap7_A (
    C(..)
  ) where

import Data.Int (Int)

import SH_Overlap7_B

instance
  {-# OVERLAPS #-}
  C [Int] where
    f _ = "[Int]"

