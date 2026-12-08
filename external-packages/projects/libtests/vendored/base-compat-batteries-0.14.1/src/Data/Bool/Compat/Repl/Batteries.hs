{-# LANGUAGE PackageImports #-}
-- | Reexports "Data.Bool.Compat"
-- from a globally unique namespace.
module Data.Bool.Compat.Repl.Batteries (
  module Data.Bool.Compat
) where
import Prelude  -- prelude-imports: no dump; list the names by hand
import "this" Data.Bool.Compat
