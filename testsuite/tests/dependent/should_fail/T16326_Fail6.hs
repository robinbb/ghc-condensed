{-# LANGUAGE GADTs #-}
module T16326_Fail6 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

data Foo :: Type -> Type where
  MkFoo :: forall a -> a -> Foo a
