{-# LANGUAGE PackageImports #-}
{-# OPTIONS_GHC -Wno-dodgy-exports -Wno-unused-imports #-}
-- | Reexports "Data.Bitraversable.Compat"
-- from a globally unique namespace.
module Data.Bitraversable.Compat.Repl.Batteries (
  module Data.Bitraversable.Compat
) where
import Prelude  -- prelude-imports: no dump; list the names by hand
import "this" Data.Bitraversable.Compat
