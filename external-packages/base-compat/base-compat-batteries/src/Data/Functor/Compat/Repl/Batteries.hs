{-# LANGUAGE PackageImports #-}
{-# OPTIONS_GHC -Wno-dodgy-exports #-}
-- | Reexports "Data.Functor.Compat"
-- from a globally unique namespace.
module Data.Functor.Compat.Repl.Batteries (
  module Data.Functor.Compat
) where
import "this" Data.Functor.Compat
