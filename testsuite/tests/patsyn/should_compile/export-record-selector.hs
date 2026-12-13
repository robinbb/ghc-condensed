{-# LANGUAGE PatternSynonyms #-}

module Foo ( A(foo, A, P) ) where

import Data.Int (Int)

data A a = A a

pattern P :: Int -> A Int
pattern P{foo} = A foo
