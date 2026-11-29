{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE Safe #-}
module SH_Overlap4_B (
    C(..)
  ) where

import Data.String (String)

class C a where
  f :: a -> String

