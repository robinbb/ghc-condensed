{-# LANGUAGE TypeFamilies #-}

module Kind where

import Prelude (undefined)

import Data.Kind (Type)

class C (a :: Type -> Type) where
  type T a

foo :: a x -> T a
foo = undefined

