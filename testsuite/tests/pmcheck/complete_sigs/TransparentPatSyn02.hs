{-# LANGUAGE PatternSynonyms #-}
-- The checker reasons about the definitions of transparent pattern
-- synonyms: a missing synonym is reported as its definition, and a clause
-- that an earlier synonym's definition covers is redundant.
module TransparentPatSyn02 where

import Prelude (Int, Bool(..))

data Choice a = Choice Bool a

pattern LeftChoice, RightChoice :: a -> Choice a
pattern LeftChoice a = Choice False a
pattern RightChoice a = Choice True a

pattern AnyChoice :: a -> Choice a
pattern AnyChoice a <- Choice _ a

incomplete :: Choice Int -> Int
incomplete (LeftChoice n) = n

redundant :: Choice Int -> Int
redundant (AnyChoice n) = n
redundant (LeftChoice n) = n
