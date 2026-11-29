{-# LANGUAGE Haskell2010, NamedDefaults #-}

module ExportMonoidProduct (default Monoid) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Monoid (Monoid, Product)

default Monoid (Product Integer)
