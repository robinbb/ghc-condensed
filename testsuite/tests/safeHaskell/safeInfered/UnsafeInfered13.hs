{-# LANGUAGE Haskell2010 #-}
{-# OPTIONS_GHC -Wunsafe -Werror #-}
module UnsafeInfered13 where

import Data.String (String)

class C a where
  f :: a -> String

instance {-# OVERLAPS #-} C a where
  f _ = "a"

