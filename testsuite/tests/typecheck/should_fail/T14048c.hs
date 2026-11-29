{-# LANGUAGE ConstraintKinds #-}
{-# LANGUAGE TypeFamilies #-}
module T14048c where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

data family   Foo :: k
data instance Foo :: Constraint
