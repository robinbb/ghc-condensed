{-# LANGUAGE TypeFamilies #-}
module T12488a_foo ( T (type A) ) where

import Prelude  -- prelude-imports: no dump; list the names by hand

data T = A

class Foo a where
  type A a
  foo :: a -> Int
