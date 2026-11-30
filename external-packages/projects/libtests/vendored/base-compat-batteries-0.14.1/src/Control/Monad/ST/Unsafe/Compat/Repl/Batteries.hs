{-# LANGUAGE PackageImports #-}
{-# OPTIONS_GHC -Wno-dodgy-exports -Wno-unused-imports #-}
-- | Reexports "Control.Monad.ST.Unsafe.Compat"
-- from a globally unique namespace.
module Control.Monad.ST.Unsafe.Compat.Repl.Batteries (
  module Control.Monad.ST.Unsafe.Compat
) where
import Prelude  -- prelude-imports: no dump; list the names by hand
import "this" Control.Monad.ST.Unsafe.Compat
