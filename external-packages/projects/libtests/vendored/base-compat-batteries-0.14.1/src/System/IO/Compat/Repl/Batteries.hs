{-# LANGUAGE PackageImports #-}
{-# OPTIONS_GHC -Wno-dodgy-exports -Wno-unused-imports #-}
-- | Reexports "System.IO.Compat"
-- from a globally unique namespace.
module System.IO.Compat.Repl.Batteries (
  module System.IO.Compat
) where
import Prelude  -- prelude-imports: no dump; list the names by hand
import "this" System.IO.Compat
