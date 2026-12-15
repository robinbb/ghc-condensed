{-# language TypeFamilies #-}

module MultiAssocDefaults where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind (Type)

class C a where
  type A a :: Type
  type A _ = Int
  type A _ = Double
