{-# LANGUAGE PartialTypeSignatures, NamedWildCards #-}
module NestedNamedExtraConstraintsWildcard where

import Prelude  -- prelude-imports: no dump; list the names by hand

foo :: Bool -> (Eq a, _a) => a
foo = undefined
