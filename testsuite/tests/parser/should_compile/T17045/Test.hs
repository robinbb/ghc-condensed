{-# LANGUAGE PackageImports #-}
module Test where

import Prelude  -- prelude-imports: no dump; list the names by hand

import "base" Prelude

-- Test that imports from implicit Prelude (a) are available, as well as package imported Prelude `()`.
b :: ()
b = a


