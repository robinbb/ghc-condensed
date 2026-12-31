{-# LANGUAGE Strict #-}

module Foo where

import Prelude

data Foo = Foo

instance Eq Foo where
  (==) Foo Foo = True
