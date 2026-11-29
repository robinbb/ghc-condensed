{-# LANGUAGE TypeFamilies, ConstraintKinds #-}

module T9838a where

import Data.Bool (Bool)
import Data.Eq (Eq)
import Data.Int (Int)
import Text.Show (Show)

type EqShow a = (Eq a, Show a)

type family F a
type instance F Int = Bool