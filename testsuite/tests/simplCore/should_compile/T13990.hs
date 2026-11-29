{-# LANGUAGE EmptyCase, GADTs #-}

module T13990 where

import Data.Bool (Bool)
import Data.Int (Int)

data T a where
  TInt :: T Int

absurd :: T Bool -> a
absurd v = case v of {}

data Foo = Foo !(T Bool)

absurdFoo :: Foo -> a
absurdFoo (Foo x) = absurd x
