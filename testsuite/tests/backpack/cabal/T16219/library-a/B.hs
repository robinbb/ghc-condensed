module B where

import Prelude  -- prelude-imports: no dump; list the names by hand

import A.Sig

exclaimA :: A -> String
exclaimA = (++ "!") . showA
