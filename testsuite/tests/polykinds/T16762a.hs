{-# LANGUAGE TypeFamilies, GADTs #-}

module T16762a where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

data SameKind :: k -> k -> Type

type family F a

-- This should jolly well be rejected!
type instance forall _a _k (_b::_k). F (SameKind _a _b) = Int
