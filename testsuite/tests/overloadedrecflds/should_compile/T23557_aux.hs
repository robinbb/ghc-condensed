{-# LANGUAGE NoFieldSelectors #-}

module T23557_aux where

import Prelude (fromInteger)

import Data.Int (Int)

foo :: Int
foo = 23

data Foo = Foo {
  foo :: Int
}
