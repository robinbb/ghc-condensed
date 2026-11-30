{-# LANGUAGE PackageImports #-}
{-# OPTIONS_GHC -Wno-dodgy-exports -Wno-unused-imports #-}
-- | Reexports "Data.Tuple.Compat"
-- from a globally unique namespace.
module Data.Tuple.Compat.Repl.Batteries (
  module Data.Tuple.Compat
) where
import Prelude  -- prelude-imports: no dump; list the names by hand
import "this" Data.Tuple.Compat
