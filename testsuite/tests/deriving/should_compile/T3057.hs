{-# LANGUAGE StandaloneDeriving, DeriveFunctor #-}
module T3057 where

import Data.Functor (Functor)

import T3057A

deriving instance Functor (MyType a)


