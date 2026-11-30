{-# LANGUAGE PackageImports #-}
{-# OPTIONS_GHC -Wno-dodgy-exports -Wno-unused-imports #-}
-- | Reexports "Foreign.ForeignPtr.Unsafe.Compat"
-- from a globally unique namespace.
module Foreign.ForeignPtr.Unsafe.Compat.Repl.Batteries (
  module Foreign.ForeignPtr.Unsafe.Compat
) where
import Prelude  -- prelude-imports: no dump; list the names by hand
import "this" Foreign.ForeignPtr.Unsafe.Compat
