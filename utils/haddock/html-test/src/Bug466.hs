{-# LANGUAGE Haskell2010 #-}
module Bug466 where

import Prelude

import Data.Kind (Type)

class Cl a where
  type Fam a :: [Type]

data X = X
instance Cl X where
  type Fam X = '[Char]
