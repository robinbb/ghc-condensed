-- !!! ds011 -- uses of "error"

module ShouldCompile where

import Prelude (error)

f = error []

g = error ""

h = error "\""

i = error "foo"
