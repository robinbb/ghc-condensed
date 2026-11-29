
module VisFlag4 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

type C :: (forall k -> k -> k) -> Constraint
class C (hk :: forall k. k -> k) where
