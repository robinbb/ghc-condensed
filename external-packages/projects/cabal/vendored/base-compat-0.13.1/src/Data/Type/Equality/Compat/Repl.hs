{-# LANGUAGE PackageImports #-}
{-# OPTIONS_GHC -fno-warn-dodgy-exports #-}
-- | Reexports "Data.Type.Equality.Compat"
-- from a globally unique namespace.
module Data.Type.Equality.Compat.Repl (
  module Data.Type.Equality.Compat
) where
import "this" Data.Type.Equality.Compat
