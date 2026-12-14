{-# LANGUAGE Haskell2010 #-}
{-# OPTIONS_GHC -Wunsafe #-}
module SH_Overlap11_A (
    C(..)
  ) where

import Data.Int (Int)

import SH_Overlap11_B

instance
  {-# OVERLAPS #-}
  C [Int] where
    f _ = "[Int]"

