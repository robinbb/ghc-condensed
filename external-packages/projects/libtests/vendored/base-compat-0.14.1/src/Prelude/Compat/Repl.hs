{-# LANGUAGE PackageImports #-}
-- | Reexports "Prelude.Compat"
-- from a globally unique namespace.
module Prelude.Compat.Repl (
  module Prelude.Compat
) where
import Prelude  -- prelude-imports: no dump; list the names by hand
import "this" Prelude.Compat
