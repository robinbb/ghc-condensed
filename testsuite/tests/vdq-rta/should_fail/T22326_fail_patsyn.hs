{-# LANGUAGE PatternSynonyms #-}

module T22326_fail_patsyn where

import Prelude  -- prelude-imports: no dump; list the names by hand

pattern MyPat = type Int