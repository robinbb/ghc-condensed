{-# LANGUAGE GADTs #-}
module Bug where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

data SameKind :: forall k. k -> k -> Type
data Foo :: forall a k (b :: k). SameKind a b -> Type where
  MkFoo :: Foo sameKind
