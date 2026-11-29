module Lib (foo) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Dep (bar)
import Dep2 (baz)

foo :: Int
foo = bar + baz
