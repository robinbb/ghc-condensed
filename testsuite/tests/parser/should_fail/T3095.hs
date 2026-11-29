{-# LANGUAGE Haskell2010 #-}
-- #3095
module T3095 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind (Type)

class Bla (forall x . x :: Type) where
