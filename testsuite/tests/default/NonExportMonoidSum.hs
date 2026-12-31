{-# LANGUAGE Haskell2010, NamedDefaults #-}

module NonExportMonoidSum () where

import Prelude

import Data.Monoid (Sum)

default Monoid (Sum Integer)
