{-# LANGUAGE PatternSynonyms #-}
module RecordPats where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- No updates
pattern Uni{a,b} <- (a, b)

foo = ("a","b") { a = "b" }
