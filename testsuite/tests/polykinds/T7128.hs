{-# LANGUAGE FunctionalDependencies
  #-}

module T7128 where

import Prelude

class Foo a (b :: k) | a -> k
instance Foo Bool False
