-- This one caused a panic in GHC 6.4

module Foo1 where

import Prelude  -- prelude-imports: no dump; list the names by hand

data List elem = Cons elem List | Nil

t1 :: List
t1 = Cons 1 Nil
