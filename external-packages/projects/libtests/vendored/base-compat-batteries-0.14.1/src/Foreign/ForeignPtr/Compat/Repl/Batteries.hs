{-# LANGUAGE PackageImports #-}
-- | Reexports "Foreign.ForeignPtr.Compat"
-- from a globally unique namespace.
module Foreign.ForeignPtr.Compat.Repl.Batteries (
  module Foreign.ForeignPtr.Compat
) where
import "this" Foreign.ForeignPtr.Compat
