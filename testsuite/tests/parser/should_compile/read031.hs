-- !!! "--" can start a legal lexeme 

module ShouldCompile where

import Data.Bool (Bool(True), (&&))

infix 2 --+, -->

ps  -->  True   = True

(--+) a b = a && b 

