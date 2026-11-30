{-# LANGUAGE Haskell2010 #-}
module Bugs where

import GHC.Records (getField)

import Prelude

data A a = A a (a -> Int)
