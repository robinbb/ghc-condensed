{-# LANGUAGE GADTs, PatternSynonyms #-}
module ShouldCompile where

import Data.Maybe (Maybe(Just))

import Data.Kind (Type)

data X :: (Type -> Type) -> Type -> Type where
  Y :: f a -> X f (Maybe a)

pattern C :: a -> X Maybe (Maybe a)
pattern C x = Y (Just x)

