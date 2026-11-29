{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE Safe #-}
module SH_Overlap2_A (
    C(..)
  ) where

import Data.Int (Int)

import SH_Overlap2_B

instance
  {-# OVERLAPS #-}
  C [Int] where
    f _ = "[Int]"

