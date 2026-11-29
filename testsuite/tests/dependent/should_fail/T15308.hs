{-# LANGUAGE GADTs #-}
module T15308 where

import Data.String (String)
import Text.Show (Show(show))

import Data.Kind

data Foo (a :: Type) :: forall b. (a -> b -> Type) -> Type where
  MkFoo :: Foo a f

f :: Foo a f -> String
f = show
