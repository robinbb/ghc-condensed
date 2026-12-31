-- !!! "--" can start a legal lexeme 

module ShouldCompile where

import Prelude

infix 2 --+, -->

_  -->  True   = True
_ --> _ = error "-->: unexpected arguments"

(--+) a b = a && b 

