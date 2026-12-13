{-# LANGUAGE TypeOperators, RoleAnnotations #-}

-- a duplicate export is an error: each operator is exported once, in a
-- different one of the three forms
module T16339
  (
    type (!)(..),
    type (+)(Plus),
    type (.)(..),
  ) where

data a ! b = Bang
data a + b = Plus
data f . g = Dot

type role (!) phantom phantom
type role (+) phantom phantom
type role (.) phantom phantom
