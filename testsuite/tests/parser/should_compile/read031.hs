-- !!! "--" can start a legal lexeme 

module ShouldCompile where

import Data.Bool (Bool(True), (&&))
import Prelude (error)

infix 2 --+, -->

_  -->  True   = True
_ --> _ = error "-->: unexpected arguments"

(--+) a b = a && b 

