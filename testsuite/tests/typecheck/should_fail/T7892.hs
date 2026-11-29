{-# LANGUAGE TypeFamilies #-}
module T7892 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind (Type)

class C (f :: Type -> Type) where
   type F (f :: Type) :: Type


