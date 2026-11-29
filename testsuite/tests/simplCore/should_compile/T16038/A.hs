{-# LANGUAGE Haskell2010 #-}
module A where

import Data.Eq (Eq)

import B

data HsExpr id
  = HsOverLit (HsOverLit id)
  | HsBracketOut (HsExpr id)
  deriving Eq

