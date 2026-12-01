{-# LANGUAGE PackageImports #-}
{-# OPTIONS_GHC -Wno-dodgy-exports #-}
-- | Reexports "Foreign.Marshal.Safe.Compat"
-- from a globally unique namespace.
module Foreign.Marshal.Safe.Compat.Repl.Batteries (
  module Foreign.Marshal.Safe.Compat
) where
import "this" Foreign.Marshal.Safe.Compat
