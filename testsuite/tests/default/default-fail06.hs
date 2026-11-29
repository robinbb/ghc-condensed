-- | Try to export an undeclared default

{-# LANGUAGE Haskell2010, NamedDefaults #-}

module ReExportUndeclared (default Monoid) where

import Prelude  -- prelude-imports: no dump; list the names by hand

default Show ((), Int)
