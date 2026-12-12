{-# LANGUAGE PatternSynonyms #-}

module InlinePatSyn_InlineMatcher where

-- Pattern with "INLINE" pragma, both builder and matcher should be inlined
import Prelude (fromInteger)

pattern InlinePattern a = [[[[a]]]]
{-# INLINE InlinePattern #-}

testInMatcher (InlinePattern _) = 1
testInMatcher _ = 2
