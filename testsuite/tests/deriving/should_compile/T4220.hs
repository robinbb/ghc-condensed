{-# LANGUAGE EmptyDataDecls, DeriveFunctor, DeriveFoldable, DeriveTraversable #-}
module T4220 where

import Prelude

data Void a deriving (Functor, Foldable, Traversable)
