{-# LANGUAGE PatternSynonyms, ViewPatterns #-}

module T20551 where

import Prelude  -- prelude-imports: no dump; list the names by hand

{-# COMPLETE T, Prelude.False #-}
pattern T :: Bool
pattern T <- ((\b -> b) -> True) where -- opaque, so that the pragma is not decided
  T = True

foo :: Bool -> Bool
foo T     = False
foo False = True
