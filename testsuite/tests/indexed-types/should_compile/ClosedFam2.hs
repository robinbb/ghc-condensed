{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE TypeFamilies #-}

module ClosedFam2 where

import Data.Maybe (Maybe)
import Data.Bool (Bool)
import Data.Int (Int)

import ClosedFam2a ()
type family Foo a where
  Foo Int = Bool
  Foo [a] = Maybe a
