{-# LANGUAGE NoFieldSelectors #-}
module T18999_NoFieldSelectors where

import Prelude (fromInteger)

import Data.Int (Int)

data Foo = Foo { bar :: Int, baz :: Int }
baz = 42

foo = Foo { bar = 23, baz = 1 }
y = foo { baz = baz }
