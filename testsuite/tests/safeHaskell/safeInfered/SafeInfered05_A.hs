{-# LANGUAGE Haskell2010 #-}
{-# OPTIONS_GHC -Wsafe #-}
module SafeInfered05_A where

import Data.Int (Int)
import Data.String (String)

class C a where
  f :: a -> String

instance {-# OVERLAPPING #-} C [Int] where
  f _ = "[Int]"

