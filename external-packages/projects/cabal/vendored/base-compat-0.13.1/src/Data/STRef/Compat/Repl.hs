{-# LANGUAGE PackageImports #-}
-- | Reexports "Data.STRef.Compat"
-- from a globally unique namespace.
module Data.STRef.Compat.Repl (
  module Data.STRef.Compat
) where
import "this" Data.STRef.Compat
