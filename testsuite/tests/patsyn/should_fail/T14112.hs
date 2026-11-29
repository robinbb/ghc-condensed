{-# LANGUAGE BangPatterns #-}
{-# LANGUAGE PatternSynonyms #-}
module T14112 where

import Prelude  -- prelude-imports: no dump; list the names by hand

pattern MyJust1 a = Just !a
