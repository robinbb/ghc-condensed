{-# LANGUAGE Haskell2010, NamedDefaults #-}

module ExportWarn ({-# WARNING "Product is also a Monoid" #-} default Monoid) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Monoid (Monoid, Sum)

default Monoid (Sum Integer)
