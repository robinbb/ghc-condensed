{-# OPTIONS_GHC -fdefer-out-of-scope-variables #-}

module Foo where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Coerce

f :: Bool
f = coerce (k :: Int)
