{-# LANGUAGE Haskell2010, NamedDefaults #-}

module ExportBitsInt (default Bits) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Bits (Bits)

default Bits (Int)
