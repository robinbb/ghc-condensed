-- Transparent pattern synonyms imported from another module: a total match
-- needs no COMPLETE pragma, and an irrefutable synonym in a do-bind needs
-- no MonadFail instance, which Identity lacks; nor does one whose view
-- pattern cannot fail.
module TransparentPatSyn03 where

import Prelude (Int, pure, (>>=), fromInteger)
import Data.Functor.Identity (Identity)
import TransparentPatSyn03A

f :: T -> Int
f (P n) = n
f Q = 0

g :: Identity Wrap -> Identity Int
g m = do
  W n <- m
  pure n

k :: Identity Wrap -> Identity Int
k m = do
  V n <- m
  pure n
