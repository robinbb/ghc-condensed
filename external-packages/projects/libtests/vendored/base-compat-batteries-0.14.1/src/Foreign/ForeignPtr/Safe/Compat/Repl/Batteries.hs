{-# LANGUAGE PackageImports #-}
{-# OPTIONS_GHC -Wno-dodgy-exports -Wno-unused-imports #-}
-- | Reexports "Foreign.ForeignPtr.Safe.Compat"
-- from a globally unique namespace.
module Foreign.ForeignPtr.Safe.Compat.Repl.Batteries (
  module Foreign.ForeignPtr.Safe.Compat
) where
import Prelude  -- prelude-imports: no dump; list the names by hand
import "this" Foreign.ForeignPtr.Safe.Compat
