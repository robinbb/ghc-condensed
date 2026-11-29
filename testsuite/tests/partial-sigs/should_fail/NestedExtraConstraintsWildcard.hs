{-# LANGUAGE PartialTypeSignatures #-}
module NestedExtraConstraintsWildcard where

import Prelude  -- prelude-imports: no dump; list the names by hand

foo :: Bool -> (Eq a, _) => a
foo = undefined
