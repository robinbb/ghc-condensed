{-# LANGUAGE PackageImports #-}
-- | Reexports "Control.Monad.Compat"
-- from a globally unique namespace.
module Control.Monad.Compat.Repl.Batteries (
  module Control.Monad.Compat
) where
import Prelude  -- prelude-imports: no dump; list the names by hand
import "this" Control.Monad.Compat
