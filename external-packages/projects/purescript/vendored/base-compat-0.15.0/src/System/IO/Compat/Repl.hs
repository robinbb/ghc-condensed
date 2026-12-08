{-# LANGUAGE PackageImports #-}
-- | Reexports "System.IO.Compat"
-- from a globally unique namespace.
module System.IO.Compat.Repl (
  module System.IO.Compat
) where
import "this" System.IO.Compat
