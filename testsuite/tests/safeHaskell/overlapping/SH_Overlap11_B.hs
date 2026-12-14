{-# LANGUAGE Haskell2010 #-}
{-# OPTIONS_GHC -Wunsafe #-}
module SH_Overlap11_B (
    C(..)
  ) where

import Data.String (String)

class C a where
  f :: a -> String

