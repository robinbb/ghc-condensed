{-# LANGUAGE Haskell2010 #-}
{-# OPTIONS_GHC -Wunsafe -Werror #-}
module UnsafeInfered14 where

import Data.String (String)

class C a where
  f :: a -> String

instance {-# OVERLAPPABLE #-} C a where
  f _ = "a"

