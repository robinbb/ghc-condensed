{-# LANGUAGE PackageImports #-}
-- | Reexports "Control.Exception.Compat"
-- from a globally unique namespace.
module Control.Exception.Compat.Repl (
  module Control.Exception.Compat
) where
import "this" Control.Exception.Compat
