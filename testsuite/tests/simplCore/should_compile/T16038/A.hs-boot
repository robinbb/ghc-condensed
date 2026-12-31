{-# LANGUAGE Haskell2010 #-}
module A where


import Prelude

import Data.Kind (Type)
data HsExpr (i :: Type)

instance Eq i => Eq (HsExpr i)

