{-# LANGUAGE Strict #-}

module Foo where

import Data.Bool (Bool(True))
import Data.Eq (Eq((==)))

data Foo = Foo

instance Eq Foo where
  (==) Foo Foo = True
