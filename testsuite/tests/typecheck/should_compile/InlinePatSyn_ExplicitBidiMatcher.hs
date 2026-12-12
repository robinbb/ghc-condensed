{-# LANGUAGE PatternSynonyms #-}

module InlinePatSyn_ExplicitBidiMatcher where

-- Explicit bidirectional pattern
import Prelude (fromInteger)

pattern ExplicitPattern x <- x:_ where
  ExplicitPattern x = [x]
{-# INLINE ExplicitPattern #-}

testMatcherofExplicitBuilder (ExplicitPattern _) = 1
testMatcherofExplicitBuilder _  = 2
