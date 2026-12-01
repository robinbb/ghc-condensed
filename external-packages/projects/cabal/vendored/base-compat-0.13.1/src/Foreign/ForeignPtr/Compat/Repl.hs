{-# LANGUAGE PackageImports #-}
{-# OPTIONS_GHC -fno-warn-dodgy-exports #-}
-- | Reexports "Foreign.ForeignPtr.Compat"
-- from a globally unique namespace.
module Foreign.ForeignPtr.Compat.Repl (
  module Foreign.ForeignPtr.Compat
) where
import "this" Foreign.ForeignPtr.Compat
