{-# LANGUAGE PackageImports #-}
{-# OPTIONS_GHC -Wno-dodgy-exports #-}
-- | Reexports "Data.Functor.Const.Compat"
-- from a globally unique namespace.
module Data.Functor.Const.Compat.Repl.Batteries (
  module Data.Functor.Const.Compat
) where
import "this" Data.Functor.Const.Compat
