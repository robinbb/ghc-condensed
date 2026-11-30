{-# LANGUAGE PackageImports #-}
{-# OPTIONS_GHC -Wno-dodgy-exports -Wno-unused-imports #-}
-- | Reexports "Numeric.Natural.Compat"
-- from a globally unique namespace.
module Numeric.Natural.Compat.Repl (
  module Numeric.Natural.Compat
) where
import Prelude  -- prelude-imports: no dump; list the names by hand
import "this" Numeric.Natural.Compat
