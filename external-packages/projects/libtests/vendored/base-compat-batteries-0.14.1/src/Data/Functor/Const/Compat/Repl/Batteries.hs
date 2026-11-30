{-# LANGUAGE PackageImports #-}
{-# OPTIONS_GHC -Wno-dodgy-exports -Wno-unused-imports #-}
-- | Reexports "Data.Functor.Const.Compat"
-- from a globally unique namespace.
module Data.Functor.Const.Compat.Repl.Batteries (
  module Data.Functor.Const.Compat
) where
import Prelude  -- prelude-imports: no dump; list the names by hand
import "this" Data.Functor.Const.Compat
