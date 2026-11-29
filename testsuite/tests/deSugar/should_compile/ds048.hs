-- !!! newtypes with a labelled field.
module ShouldCompile where

import Data.Eq (Eq)
import Data.Int (Int)
import Prelude (Num((+)))

newtype Foo = Foo { x :: Int } deriving (Eq)

f :: Foo -> Foo -> Int
f a b = x a + x b
