{-# LANGUAGE PatternSynonyms #-}

module InlinePatSyn_InlinableBuilder where

import Prelude (fromInteger)

import Prelude (Num((+)))

-- Pattern with "INLINE" pragma, both builder and matcher should be inlined
pattern InlinablePattern a = [[[[a]]]]
{-# INLINABLE InlinablePattern #-}

testInBuilder x = InlinablePattern (x+1)
