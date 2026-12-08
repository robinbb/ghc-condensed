{-# LANGUAGE PackageImports #-}
-- | Reexports "Debug.Trace.Compat"
-- from a globally unique namespace.
module Debug.Trace.Compat.Repl.Batteries (
  module Debug.Trace.Compat
) where
import "this" Debug.Trace.Compat
