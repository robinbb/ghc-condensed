{-# LANGUAGE PackageImports #-}
{-# OPTIONS_GHC -Wno-dodgy-exports #-}
-- | Reexports "Data.Traversable.Compat"
-- from a globally unique namespace.
module Data.Traversable.Compat.Repl.Batteries (
  module Data.Traversable.Compat
) where
import "this" Data.Traversable.Compat
