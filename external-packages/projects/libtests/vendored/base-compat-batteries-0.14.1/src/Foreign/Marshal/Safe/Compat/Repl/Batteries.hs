{-# LANGUAGE PackageImports #-}
{-# OPTIONS_GHC -Wno-dodgy-exports -Wno-unused-imports #-}
-- | Reexports "Foreign.Marshal.Safe.Compat"
-- from a globally unique namespace.
module Foreign.Marshal.Safe.Compat.Repl.Batteries (
  module Foreign.Marshal.Safe.Compat
) where
import Prelude  -- prelude-imports: no dump; list the names by hand
import "this" Foreign.Marshal.Safe.Compat
