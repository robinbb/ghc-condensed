{-# LANGUAGE Haskell2010 #-}

module Foo where

import Prelude  -- prelude-imports: no dump; list the names by hand

class C a
instance C Int

newtype Foo = Foo Int
    deriving C

