{-# LANGUAGE PackageImports #-}
-- | Reexports "Control.Concurrent.Compat"
-- from a globally unique namespace.
module Control.Concurrent.Compat.Repl.Batteries (
  module Control.Concurrent.Compat
) where
import "this" Control.Concurrent.Compat
