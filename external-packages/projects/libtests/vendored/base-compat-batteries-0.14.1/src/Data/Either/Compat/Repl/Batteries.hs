{-# LANGUAGE PackageImports #-}
{-# OPTIONS_GHC -Wno-dodgy-exports #-}
-- | Reexports "Data.Either.Compat"
-- from a globally unique namespace.
module Data.Either.Compat.Repl.Batteries (
  module Data.Either.Compat
) where
import Prelude  -- prelude-imports: no dump; list the names by hand
import "this" Data.Either.Compat
