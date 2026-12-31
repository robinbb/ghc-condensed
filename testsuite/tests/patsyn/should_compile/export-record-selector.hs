{-# LANGUAGE PatternSynonyms #-}

module Foo ( A(foo, A, P) ) where

import Prelude

data A a = A a

pattern P :: Int -> A Int
pattern P{foo} = A foo
