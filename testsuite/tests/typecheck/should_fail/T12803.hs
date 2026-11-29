{-# LANGUAGE UndecidableInstances,
             TypeFamilies, FunctionalDependencies #-}

module T10778 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind (Type)

type family F a :: Type
class C a b | a -> b

instance C p (F q) => C p [q]
-- This instance should fail the (liberal) coverage condition
