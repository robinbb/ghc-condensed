{-# LANGUAGE RoleAnnotations #-}
module Data.Map where
import Prelude  -- prelude-imports: no dump; list the names by hand
type role Map nominal representational
data Map k a = Map
instance Functor (Map k) where
    fmap _ Map = Map
