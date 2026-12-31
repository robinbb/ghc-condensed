{-# LANGUAGE Haskell2010 #-}
module B where

import Prelude

import {-# SOURCE #-} A (HsExpr)

data HsOverLit id
  = OverLit (HsExpr id)
  deriving Eq
