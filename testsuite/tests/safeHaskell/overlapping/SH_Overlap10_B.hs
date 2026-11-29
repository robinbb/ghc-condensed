{-# LANGUAGE Haskell2010 #-}
{-# OPTIONS_GHC -fwarn-unsafe #-}
module SH_Overlap10_B (
    C(..)
  ) where

import Data.String (String)

class C a where
  f :: a -> String

