{-# LANGUAGE PackageImports #-}
{-# OPTIONS_GHC -Wno-dodgy-exports -Wno-unused-imports #-}
-- | Reexports "Foreign.Marshal.Compat"
-- from a globally unique namespace.
module Foreign.Marshal.Compat.Repl.Batteries (
  module Foreign.Marshal.Compat
) where
import Prelude  -- prelude-imports: no dump; list the names by hand
import "this" Foreign.Marshal.Compat
