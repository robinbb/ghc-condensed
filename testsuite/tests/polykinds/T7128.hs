{-# LANGUAGE FunctionalDependencies
  #-}

module T7128 where

import Data.Bool (Bool(False))

class Foo a (b :: k) | a -> k
instance Foo Bool False
