{-# LANGUAGE PatternSynonyms #-}
module RecordPats where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- No updates
pattern Uni{a} <- Just a

qux = a (Just True)

qux2 (Uni b) = b

foo = Uni { a = "b" }
