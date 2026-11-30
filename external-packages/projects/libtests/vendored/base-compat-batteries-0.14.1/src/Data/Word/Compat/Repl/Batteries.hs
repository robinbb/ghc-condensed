{-# LANGUAGE PackageImports #-}
{-# OPTIONS_GHC -Wno-dodgy-exports -Wno-unused-imports #-}
-- | Reexports "Data.Word.Compat"
-- from a globally unique namespace.
module Data.Word.Compat.Repl.Batteries (
  module Data.Word.Compat
) where
import Prelude  -- prelude-imports: no dump; list the names by hand
import "this" Data.Word.Compat
