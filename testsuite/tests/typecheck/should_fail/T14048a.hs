{-# LANGUAGE ConstraintKinds #-}
module T14048a where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

data Foo :: Constraint
