{-# LANGUAGE TypeFamilies #-}

module T12386 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind (Type)

class C a where
   type family F a t :: Type

   type family T a :: Type
   type T a = F a
