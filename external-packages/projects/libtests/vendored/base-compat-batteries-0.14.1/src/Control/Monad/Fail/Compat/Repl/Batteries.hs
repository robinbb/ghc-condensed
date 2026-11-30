{-# LANGUAGE PackageImports #-}
{-# OPTIONS_GHC -Wno-dodgy-exports -Wno-unused-imports #-}
-- | Reexports "Control.Monad.Fail.Compat"
-- from a globally unique namespace.
module Control.Monad.Fail.Compat.Repl.Batteries (
  module Control.Monad.Fail.Compat
) where
import Prelude  -- prelude-imports: no dump; list the names by hand
import "this" Control.Monad.Fail.Compat
