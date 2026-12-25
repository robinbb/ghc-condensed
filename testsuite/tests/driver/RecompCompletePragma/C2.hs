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

-- Q is changed to use a different BoolValue, but P remains the same
pattern Q :: MyType
pattern Q = BoolValue False

{-# COMPLETE P, Q, StringValue #-}