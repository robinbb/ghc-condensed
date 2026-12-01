{-# LANGUAGE PackageImports #-}
{-# OPTIONS_GHC -Wno-dodgy-exports #-}
-- | Reexports "Foreign.ForeignPtr.Safe.Compat"
-- from a globally unique namespace.
module Foreign.ForeignPtr.Safe.Compat.Repl.Batteries (
  module Foreign.ForeignPtr.Safe.Compat
) where
import "this" Foreign.ForeignPtr.Safe.Compat
