{-# LANGUAGE PackageImports #-}
{-# OPTIONS_GHC -Wno-dodgy-exports #-}
-- | Reexports "Data.Monoid.Compat"
-- from a globally unique namespace.
module Data.Monoid.Compat.Repl.Batteries (
  module Data.Monoid.Compat
) where
import Prelude  -- prelude-imports: no dump; list the names by hand
import "this" Data.Monoid.Compat
