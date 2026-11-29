{-# LANGUAGE TypeAbstractions #-}

module T22560_fail_a where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind (Type)

-- NB: the inferred forall is always skipped
type P :: forall {k}. k -> Type
data P @k a = MkP k