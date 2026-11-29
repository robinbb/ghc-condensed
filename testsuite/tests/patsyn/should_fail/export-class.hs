{-# LANGUAGE PatternSynonyms #-}

module Foo (MyClass(.., P)) where

import Prelude  -- prelude-imports: no dump; list the names by hand

pattern P = Nothing

class MyClass a where
  foo :: a -> Int
