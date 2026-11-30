{-# LANGUAGE PackageImports #-}
{-# OPTIONS_GHC -Wno-dodgy-exports -Wno-unused-imports #-}
-- | Reexports "Control.Exception.Compat"
-- from a globally unique namespace.
module Control.Exception.Compat.Repl.Batteries (
  module Control.Exception.Compat
) where
import Prelude  -- prelude-imports: no dump; list the names by hand
import "this" Control.Exception.Compat
