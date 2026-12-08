{-# LANGUAGE PackageImports #-}
-- | Reexports "System.Exit.Compat"
-- from a globally unique namespace.
module System.Exit.Compat.Repl.Batteries (
  module System.Exit.Compat
) where
import "this" System.Exit.Compat
