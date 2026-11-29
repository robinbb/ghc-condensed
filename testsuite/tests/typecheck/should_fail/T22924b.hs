module T22924b where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Coerce

newtype R = MkR [R]
newtype S = MkS [S]

f :: R -> S
-- Blows the typechecker reduction stack
f = coerce
