{-# LANGUAGE Haskell2010 #-}

module ClosedFam2 where

import Prelude

import ClosedFam2a ()
type family Foo a where
  Foo Int = Bool
  Foo [a] = Maybe a
