-- trac #2307
-- This was accepted due to a bug in GHC

{-# LANGUAGE FunctionalDependencies,
             UndecidableInstances #-}

module Foo where

import Prelude  -- prelude-imports: no dump; list the names by hand

class C a b c | b -> c
instance C Bool Int Float
instance C Char Int Double

