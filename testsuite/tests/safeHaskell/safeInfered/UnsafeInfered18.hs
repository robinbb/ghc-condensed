{-# LANGUAGE Haskell2010 #-}
{-# OPTIONS_GHC -Wunsafe #-}
module UnsafeInfered18 where

import Data.String (String)

class C a where
  f :: a -> String

instance C a where
  f _ = "a"

