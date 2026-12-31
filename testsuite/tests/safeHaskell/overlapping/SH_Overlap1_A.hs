{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE Safe #-}
module SH_Overlap1_A (
    C(..)
  ) where

import Prelude

import SH_Overlap1_B

instance
  {-# OVERLAPS #-}
  C [Int] where
    f _ = "[Int]"

