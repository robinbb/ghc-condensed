{-# LANGUAGE PackageImports #-}
{-# OPTIONS_GHC -Wno-dodgy-exports -Wno-unused-imports #-}
-- | Reexports "Text.Read.Compat"
-- from a globally unique namespace.
module Text.Read.Compat.Repl.Batteries (
  module Text.Read.Compat
) where
import Prelude  -- prelude-imports: no dump; list the names by hand
import "this" Text.Read.Compat
