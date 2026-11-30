{-# LANGUAGE PackageImports #-}
{-# OPTIONS_GHC -Wno-dodgy-exports -Wno-unused-imports #-}
-- | Reexports "Foreign.Marshal.Unsafe.Compat"
-- from a globally unique namespace.
module Foreign.Marshal.Unsafe.Compat.Repl.Batteries (
  module Foreign.Marshal.Unsafe.Compat
) where
import Prelude  -- prelude-imports: no dump; list the names by hand
import "this" Foreign.Marshal.Unsafe.Compat
