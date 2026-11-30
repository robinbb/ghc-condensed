{-# LANGUAGE PackageImports #-}
{-# OPTIONS_GHC -Wno-dodgy-exports -Wno-unused-imports #-}
-- | Reexports "Type.Reflection.Compat"
-- from a globally unique namespace.
module Type.Reflection.Compat.Repl.Batteries (
  module Type.Reflection.Compat
) where
import Prelude  -- prelude-imports: no dump; list the names by hand
import "this" Type.Reflection.Compat
