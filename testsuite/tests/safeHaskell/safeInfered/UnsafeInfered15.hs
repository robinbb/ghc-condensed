{-# LANGUAGE Haskell2010 #-}
{-# OPTIONS_GHC -fwarn-unsafe -Werror #-}
module UnsafeInfered15 where

import Data.String (String)

class C a where
  f :: a -> String

instance {-# OVERLAPPING #-} C a where
  f _ = "a"

