{-# LANGUAGE Haskell2010, NamedDefaults #-}

-- Dummy is exported so that a module re-export of this module exports
-- something: a module re-export that exports nothing is an error.
module ExportShowSum (default Show, Dummy(..)) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Monoid (Sum)

default Show (Sum Integer)

data Dummy = Dummy
