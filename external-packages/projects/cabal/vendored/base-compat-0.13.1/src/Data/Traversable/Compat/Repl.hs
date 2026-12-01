{-# LANGUAGE PackageImports #-}
{-# OPTIONS_GHC -fno-warn-dodgy-exports #-}
-- | Reexports "Data.Traversable.Compat"
-- from a globally unique namespace.
module Data.Traversable.Compat.Repl (
  module Data.Traversable.Compat
) where
import "this" Data.Traversable.Compat
