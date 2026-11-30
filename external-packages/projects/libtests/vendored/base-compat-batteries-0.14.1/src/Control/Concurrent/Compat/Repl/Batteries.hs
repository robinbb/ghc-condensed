{-# LANGUAGE PackageImports #-}
{-# OPTIONS_GHC -Wno-dodgy-exports -Wno-unused-imports #-}
-- | Reexports "Control.Concurrent.Compat"
-- from a globally unique namespace.
module Control.Concurrent.Compat.Repl.Batteries (
  module Control.Concurrent.Compat
) where
import Prelude  -- prelude-imports: no dump; list the names by hand
import "this" Control.Concurrent.Compat
