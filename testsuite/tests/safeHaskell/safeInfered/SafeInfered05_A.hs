{-# LANGUAGE Haskell2010 #-}
{-# OPTIONS_GHC -Wsafe #-}
module SafeInfered05_A where

import Prelude

class C a where
  f :: a -> String

instance {-# OVERLAPPING #-} C [Int] where
  f _ = "[Int]"

