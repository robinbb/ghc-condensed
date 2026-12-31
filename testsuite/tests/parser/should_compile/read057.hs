
{-# LANGUAGE GeneralizedNewtypeDeriving #-}

module Foo where

import Prelude

class C a
instance C Int

newtype Foo = Foo Int
    deriving C

