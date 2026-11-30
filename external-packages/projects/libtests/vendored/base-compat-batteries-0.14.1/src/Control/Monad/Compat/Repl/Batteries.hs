{-# LANGUAGE PackageImports #-}
{-# OPTIONS_GHC -Wno-dodgy-exports -Wno-unused-imports #-}
-- | Reexports "Control.Monad.Compat"
-- from a globally unique namespace.
module Control.Monad.Compat.Repl.Batteries (
  module Control.Monad.Compat
) where
import Prelude  -- prelude-imports: no dump; list the names by hand
import "this" Control.Monad.Compat
