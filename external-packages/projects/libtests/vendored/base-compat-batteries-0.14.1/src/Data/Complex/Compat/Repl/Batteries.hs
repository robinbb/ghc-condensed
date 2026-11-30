{-# LANGUAGE PackageImports #-}
{-# OPTIONS_GHC -Wno-dodgy-exports -Wno-unused-imports #-}
-- | Reexports "Data.Complex.Compat"
-- from a globally unique namespace.
module Data.Complex.Compat.Repl.Batteries (
  module Data.Complex.Compat
) where
import Prelude  -- prelude-imports: no dump; list the names by hand
import "this" Data.Complex.Compat
