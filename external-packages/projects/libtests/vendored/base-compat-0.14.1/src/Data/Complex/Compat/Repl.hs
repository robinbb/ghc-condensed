{-# LANGUAGE PackageImports #-}
-- | Reexports "Data.Complex.Compat"
-- from a globally unique namespace.
module Data.Complex.Compat.Repl (
  module Data.Complex.Compat
) where
import "this" Data.Complex.Compat
