{-# LANGUAGE TypeFamilies, LiberalTypeSynonyms #-}
module T7809 where

import Prelude  -- prelude-imports: no dump; list the names by hand

type PolyId = (forall a. a -> a)

type family F a

foo :: F PolyId
foo = undefined