{-# LANGUAGE Haskell2010 #-}
{-# OPTIONS_GHC -Wunsafe -Werror #-}
module UnsafeInfered17 where

import Data.String (String)

class C a where
  f :: a -> String

instance {-# INCOHERENT #-} C a where
  f _ = "a"

