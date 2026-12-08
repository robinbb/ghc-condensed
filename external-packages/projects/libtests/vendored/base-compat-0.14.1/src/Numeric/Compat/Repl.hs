{-# LANGUAGE PackageImports #-}
-- | Reexports "Numeric.Compat"
-- from a globally unique namespace.
module Numeric.Compat.Repl (
  module Numeric.Compat
) where
import Prelude  -- prelude-imports: no dump; list the names by hand
import "this" Numeric.Compat
