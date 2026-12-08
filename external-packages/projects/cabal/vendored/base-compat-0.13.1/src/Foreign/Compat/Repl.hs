{-# LANGUAGE PackageImports #-}
-- | Reexports "Foreign.Compat"
-- from a globally unique namespace.
module Foreign.Compat.Repl (
  module Foreign.Compat
) where
import "this" Foreign.Compat
