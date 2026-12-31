{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE Safe #-}
module SH_Overlap3_B (
    C(..)
  ) where

import Prelude

class C a where
  f :: a -> String

