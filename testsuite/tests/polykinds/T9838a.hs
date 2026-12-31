{-# LANGUAGE ConstraintKinds #-}

module T9838a where

import Prelude

type EqShow a = (Eq a, Show a)

type family F a
type instance F Int = Bool