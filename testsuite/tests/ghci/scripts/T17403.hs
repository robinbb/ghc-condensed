{-# LANGUAGE ConstraintKinds #-}
module T17403 where

import Data.String (String)

import Data.Kind

f :: (() :: Constraint) => String
f = "hello world"
