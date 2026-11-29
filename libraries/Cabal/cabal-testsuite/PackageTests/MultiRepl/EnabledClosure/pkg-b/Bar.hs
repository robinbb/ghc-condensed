module Bar where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Foo

bar :: Int
bar = foo + foo
