{-# LANGUAGE Haskell2010 #-}
{-# OPTIONS_GHC -fwarn-unsafe #-}
module SH_Overlap9_A (
    C(..)
  ) where

import Data.Int (Int)

import SH_Overlap9_B

instance
  {-# OVERLAPS #-}
  C [Int] where
    f _ = "[Int]"

