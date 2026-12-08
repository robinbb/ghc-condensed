{-# LANGUAGE PackageImports #-}
-- | Reexports "Data.List.Compat"
-- from a globally unique namespace.
module Data.List.Compat.Repl.Batteries (
  module Data.List.Compat
) where
import "this" Data.List.Compat
