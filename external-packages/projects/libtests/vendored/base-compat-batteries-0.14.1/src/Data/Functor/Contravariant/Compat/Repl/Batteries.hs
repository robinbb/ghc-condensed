{-# LANGUAGE PackageImports #-}
{-# OPTIONS_GHC -Wno-dodgy-exports -Wno-unused-imports #-}
-- | Reexports "Data.Functor.Contravariant.Compat"
-- from a globally unique namespace.
module Data.Functor.Contravariant.Compat.Repl.Batteries (
  module Data.Functor.Contravariant.Compat
) where
import Prelude  -- prelude-imports: no dump; list the names by hand
import "this" Data.Functor.Contravariant.Compat
