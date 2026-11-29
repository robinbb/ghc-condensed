-- Test for trac #2141

module Foo where

import Data.Eq (Eq)

foo :: () -> ()
foo x = x { foo = 1 }
