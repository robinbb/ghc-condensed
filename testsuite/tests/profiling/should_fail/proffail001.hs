
module Foo where

import Prelude  -- prelude-imports: no dump; list the names by hand

wibble :: a
wibble = {-# SCC "foo bar" #-} wibble

