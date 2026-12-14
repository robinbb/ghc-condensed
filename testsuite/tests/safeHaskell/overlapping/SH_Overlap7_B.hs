{-# LANGUAGE Haskell2010 #-}
{-# OPTIONS_GHC -Wunsafe #-}
{-# LANGUAGE Safe #-}
module SH_Overlap7_B (
    C(..)
  ) where

import Data.String (String)

class C a where
  f :: a -> String

