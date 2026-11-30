{-# LANGUAGE PackageImports #-}
{-# OPTIONS_GHC -Wno-dodgy-exports -Wno-unused-imports #-}
-- | Reexports "Data.List.Compat"
-- from a globally unique namespace.
module Data.List.Compat.Repl.Batteries (
  module Data.List.Compat
) where
import Prelude  -- prelude-imports: no dump; list the names by hand
import "this" Data.List.Compat
