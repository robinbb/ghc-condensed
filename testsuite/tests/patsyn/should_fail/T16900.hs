{-# LANGUAGE PatternSynonyms #-}
module T16900 where

import Prelude  -- prelude-imports: no dump; list the names by hand

pattern P1 = P2
pattern P2 = P1
