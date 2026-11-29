{-# LANGUAGE TypeOperators #-}
module T14580 where
import Prelude  -- prelude-imports: no dump; list the names by hand
import Data.Kind

type Cat ob = ob -> ob -> Type
data ISO' :: Cat i -> i -> i -> Type
type ISO cat a b = ISO' cat a b -> Type
type (a <--> b) iso cat = ISO (iso :: cat a b)
