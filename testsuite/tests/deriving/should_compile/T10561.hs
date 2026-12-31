{-# LANGUAGE DeriveFunctor #-}

module T10561 where

import Prelude

newtype Compose f g a = Compose (f (g a)) deriving Functor
