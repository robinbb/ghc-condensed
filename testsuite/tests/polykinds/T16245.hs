{-# LANGUAGE ConstraintKinds #-}
{-# LANGUAGE QuantifiedConstraints #-}
{-# LANGUAGE TypeAbstractions #-}
module T16245 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

type Const a b = a

type SameKind :: k -> k -> Constraint
type SameKind a b = ()

type C :: forall a. Const Type a -> Constraint
class (forall (b :: k). SameKind a b) => C @a k
