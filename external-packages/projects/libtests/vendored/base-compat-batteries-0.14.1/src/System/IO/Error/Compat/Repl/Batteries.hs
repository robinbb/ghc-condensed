{-# LANGUAGE PackageImports #-}
{-# OPTIONS_GHC -Wno-dodgy-exports #-}
-- | Reexports "System.IO.Error.Compat"
-- from a globally unique namespace.
module System.IO.Error.Compat.Repl.Batteries (
  module System.IO.Error.Compat
) where
import Prelude  -- prelude-imports: no dump; list the names by hand
import "this" System.IO.Error.Compat
