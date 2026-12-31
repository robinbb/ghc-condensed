{-# LANGUAGE Haskell2010 #-}
{-# OPTIONS_GHC -Wunsafe -Werror #-}
module UnsafeInfered19 where

import Prelude

class C a where
  f :: a -> String

instance C a where
  f _ = "a"

