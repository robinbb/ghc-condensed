{-# LANGUAGE DeriveFunctor #-}

module T10561 where

import Data.Functor (Functor)

newtype Compose f g a = Compose (f (g a)) deriving Functor
