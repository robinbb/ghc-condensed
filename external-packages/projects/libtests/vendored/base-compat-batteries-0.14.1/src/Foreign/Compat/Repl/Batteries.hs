{-# LANGUAGE PackageImports #-}
-- | Reexports "Foreign.Compat"
-- from a globally unique namespace.
module Foreign.Compat.Repl.Batteries (
  module Foreign.Compat
) where
import Prelude  -- prelude-imports: no dump; list the names by hand
import "this" Foreign.Compat
