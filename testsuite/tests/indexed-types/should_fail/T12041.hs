{-# Language TypeFamilies #-}

module T12041 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

class Category (p :: i -> i -> Type) where
  type Ob p :: i -> Constraint

data I a b
instance Category I where
  type Ob I = (~) Int
