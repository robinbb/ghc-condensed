{-# LANGUAGE PatternSynonyms #-}

module InlinePatSyn_InlinableMatcher where

-- Pattern with "INLINE" pragma, both builder and matcher should be inlined
import Prelude

pattern InlinablePattern a = [[[[a]]]]
{-# INLINEABLE InlinablePattern #-}

testInMatcher (InlinablePattern _) = 1
testInMatcher _ = 2
