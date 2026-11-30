{-# LANGUAGE PackageImports #-}
{-# OPTIONS_GHC -Wno-dodgy-exports -Wno-unused-imports #-}
-- | Reexports "Data.Bifoldable1.Compat"
-- from a globally unique namespace.
module Data.Bifoldable1.Compat.Repl.Batteries (
  module Data.Bifoldable1.Compat
) where
import Prelude  -- prelude-imports: no dump; list the names by hand
import "this" Data.Bifoldable1.Compat
