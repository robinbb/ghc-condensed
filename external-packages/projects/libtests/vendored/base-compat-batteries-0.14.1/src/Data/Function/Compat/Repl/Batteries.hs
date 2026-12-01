{-# LANGUAGE PackageImports #-}
{-# OPTIONS_GHC -Wno-dodgy-exports #-}
-- | Reexports "Data.Function.Compat"
-- from a globally unique namespace.
module Data.Function.Compat.Repl.Batteries (
  module Data.Function.Compat
) where
import Prelude  -- prelude-imports: no dump; list the names by hand
import "this" Data.Function.Compat
