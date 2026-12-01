{-# LANGUAGE TypeFamilies #-}

module ClosedFam1 where

import Data.Maybe (Maybe)
import Data.Bool (Bool)
import Data.Int (Int)

import ClosedFam1a ()
type family Foo a where
  Foo Int = Bool
  Foo [a] = Maybe a
