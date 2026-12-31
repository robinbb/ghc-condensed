-- Test for trac #2141

module Foo where

import Prelude

foo :: () -> ()
foo x = x { foo = 1 }
