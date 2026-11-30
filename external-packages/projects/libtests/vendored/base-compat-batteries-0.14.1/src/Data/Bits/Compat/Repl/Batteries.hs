{-# LANGUAGE PackageImports #-}
{-# OPTIONS_GHC -Wno-dodgy-exports -Wno-unused-imports #-}
-- | Reexports "Data.Bits.Compat"
-- from a globally unique namespace.
module Data.Bits.Compat.Repl.Batteries (
  module Data.Bits.Compat
) where
import Prelude  -- prelude-imports: no dump; list the names by hand
import "this" Data.Bits.Compat
