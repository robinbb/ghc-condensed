{-# LANGUAGE GADTs, TypeOperators #-}
module Foo where

import Prelude (type (~))

class (a ~ b) => C a b where
  op :: a -> a -> b

f :: C a b => a -> b
f x = op x x
