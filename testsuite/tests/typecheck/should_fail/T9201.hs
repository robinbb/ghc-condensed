{-# LANGUAGE FunctionalDependencies #-}

module T9201 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind (Type, Constraint)

type MonoidalCCC :: (x -> y) -> (y -> y -> Type) -> Constraint
class MonoidalCCC f d | f -> d where
  ret :: d a (f a)
