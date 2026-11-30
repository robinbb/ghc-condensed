{-# LANGUAGE PackageImports #-}
{-# OPTIONS_GHC -Wno-dodgy-exports -Wno-unused-imports #-}
-- | Reexports "Foreign.Marshal.Array.Compat"
-- from a globally unique namespace.
module Foreign.Marshal.Array.Compat.Repl.Batteries (
  module Foreign.Marshal.Array.Compat
) where
import Prelude  -- prelude-imports: no dump; list the names by hand
import "this" Foreign.Marshal.Array.Compat
