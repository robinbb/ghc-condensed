{-# LANGUAGE PackageImports #-}
-- | Reexports "Control.Concurrent.MVar.Compat"
-- from a globally unique namespace.
module Control.Concurrent.MVar.Compat.Repl.Batteries (
  module Control.Concurrent.MVar.Compat
) where
import "this" Control.Concurrent.MVar.Compat
