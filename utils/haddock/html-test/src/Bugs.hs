{-# LANGUAGE Haskell2010 #-}
module Bugs where

import Prelude

data A a = A a (a -> Int)
