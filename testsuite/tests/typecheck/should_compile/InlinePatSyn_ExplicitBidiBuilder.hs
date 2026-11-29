{-# LANGUAGE PatternSynonyms #-}

module InlinePatSyn_ExplicitBidiBuilder where

import Prelude (Num((+)))

-- Explicit bidirectional pattern
pattern ExplicitPattern x <- x:xs where
  ExplicitPattern x = [x]
{-# INLINE ExplicitPattern #-}

testExplicitBuilder x = ExplicitPattern (x+1)
