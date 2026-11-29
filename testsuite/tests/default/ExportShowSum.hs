{-# LANGUAGE Haskell2010, NamedDefaults #-}

module ExportShowSum (default Show) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Monoid (Monoid, Sum)

default Show (Sum Integer)
