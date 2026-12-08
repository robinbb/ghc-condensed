{-# LANGUAGE PackageImports #-}
-- | Reexports "Data.Version.Compat"
-- from a globally unique namespace.
module Data.Version.Compat.Repl.Batteries (
  module Data.Version.Compat
) where
import "this" Data.Version.Compat
