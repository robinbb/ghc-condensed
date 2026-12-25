{-# LANGUAGE PatternSynonyms, ViewPatterns #-}
module RecompCompletePragmaC where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- Define a data type
data MyType = IntValue Int | BoolValue Bool | StringValue String

-- Define pattern synonyms for the data type
-- P is opaque (a view that can fail), so the checker leaves the COMPLETE
-- pragma, the subject of this test, undecided
pattern P :: MyType
pattern P <- (isP -> True) where P = IntValue 42

isP :: MyType -> Bool
isP (IntValue 42) = True
isP _ = False

pattern Q :: MyType
pattern Q = BoolValue True

{-# COMPLETE P, Q, StringValue #-}