{-# LANGUAGE PatternSynonyms #-}
-- A COMPLETE pragma whose members the checker sees through, and which do
-- not cover their type, is false: an error naming a value they miss. It
-- would otherwise make a match that misses that value pass the checker.
module TransparentPatSyn05 where

import Prelude (Bool(..), Int, type (~))

data Choice a = Choice Bool a

pattern LeftChoice :: a -> Choice a
pattern LeftChoice a = Choice False a
{-# COMPLETE LeftChoice #-}

data T = A | B | C
{-# COMPLETE A, B #-}

data G a where
  GI :: G Int
  GB :: G Bool

pattern PI :: () => (a ~ Int) => G a
pattern PI = GI
{-# COMPLETE PI #-}
