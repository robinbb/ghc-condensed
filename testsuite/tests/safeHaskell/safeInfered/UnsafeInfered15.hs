{-# LANGUAGE Haskell2010 #-}
{-# OPTIONS_GHC -Wunsafe -Werror #-}
module UnsafeInfered15 where

import Prelude

class C a where
  f :: a -> String

instance {-# OVERLAPPING #-} C a where
  f _ = "a"

