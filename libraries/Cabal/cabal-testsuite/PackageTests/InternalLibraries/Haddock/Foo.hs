module Foo where

import Prelude  -- prelude-imports: no dump; list the names by hand

import InternalBefore

foo :: Int
foo = internalBefore
