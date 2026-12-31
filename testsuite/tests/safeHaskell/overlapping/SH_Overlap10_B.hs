{-# LANGUAGE Haskell2010 #-}
{-# OPTIONS_GHC -Wunsafe #-}
module SH_Overlap10_B (
    C(..)
  ) where

import Prelude

class C a where
  f :: a -> String

