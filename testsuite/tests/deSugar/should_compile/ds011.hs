-- !!! ds011 -- uses of "error"

module ShouldCompile where

import Prelude

f = error []

g = error ""

h = error "\""

i = error "foo"
