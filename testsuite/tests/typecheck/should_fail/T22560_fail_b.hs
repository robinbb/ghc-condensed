{-# LANGUAGE TypeAbstractions #-}

module T22560_fail_b where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind (Type)

type P :: forall a -> Type
data P @a = MkP