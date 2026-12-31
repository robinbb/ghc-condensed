{-# LANGUAGE ConstraintKinds #-}
module T17403 where

import Prelude

import Data.Kind

f :: (() :: Constraint) => String
f = "hello world"
