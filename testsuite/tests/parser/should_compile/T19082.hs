{-# LANGUAGE PackageImports #-}

module Foo (String) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import "base" Prelude hiding (String)

data String = String
