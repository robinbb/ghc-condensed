{-# language PatternSynonyms #-}

module PatSynArity where

import Prelude  -- prelude-imports: no dump; list the names by hand

pattern P :: Int -> (Int, Int)
pattern P a b = (a, b)
