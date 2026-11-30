{-# LANGUAGE PackageImports #-}
{-# OPTIONS_GHC -Wno-dodgy-exports -Wno-unused-imports #-}
-- | Reexports "Text.Read.Lex.Compat"
-- from a globally unique namespace.
module Text.Read.Lex.Compat.Repl.Batteries (
  module Text.Read.Lex.Compat
) where
import Prelude  -- prelude-imports: no dump; list the names by hand
import "this" Text.Read.Lex.Compat
