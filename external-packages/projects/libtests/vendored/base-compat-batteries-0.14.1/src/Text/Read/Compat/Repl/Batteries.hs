{-# LANGUAGE PackageImports #-}
-- | Reexports "Text.Read.Compat"
-- from a globally unique namespace.
module Text.Read.Compat.Repl.Batteries (
  module Text.Read.Compat
) where
import Prelude  -- prelude-imports: no dump; list the names by hand
import "this" Text.Read.Compat
