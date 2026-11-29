{-# LANGUAGE GADTs #-}

module T13988 where

import Prelude (type (~))

import Data.Kind

data Foo (a :: k) where
  MkFoo :: (k ~ Type) => Foo (a :: k)
