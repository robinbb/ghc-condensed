{-# LANGUAGE Haskell2010, NamedDefaults #-}

module ExportImplicitMonoidProduct where

import Prelude

import Data.Monoid (Product)
import ExportShowSum ()

default Monoid (Product Integer)
