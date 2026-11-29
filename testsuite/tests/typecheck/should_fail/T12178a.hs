{-# LANGUAGE PatternSynonyms #-}

module T12178a where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- Trying to inline a data constructor fails
data L a = C a (L a) | T
{-# INLINE C #-}
