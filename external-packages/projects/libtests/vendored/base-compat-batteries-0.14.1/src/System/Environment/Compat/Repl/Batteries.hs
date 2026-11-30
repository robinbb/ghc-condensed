{-# LANGUAGE PackageImports #-}
{-# OPTIONS_GHC -Wno-dodgy-exports -Wno-unused-imports #-}
-- | Reexports "System.Environment.Compat"
-- from a globally unique namespace.
module System.Environment.Compat.Repl.Batteries (
  module System.Environment.Compat
) where
import Prelude  -- prelude-imports: no dump; list the names by hand
import "this" System.Environment.Compat
