{-# LANGUAGE PatternSynonyms, ViewPatterns #-}

module T12489 where
import Prelude  -- prelude-imports: no dump; list the names by hand
pattern P :: a -> b
pattern P a <- (undefined -> a)
