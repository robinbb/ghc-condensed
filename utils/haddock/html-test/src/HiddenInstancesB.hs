{-# LANGUAGE Haskell2010 #-}
module HiddenInstancesB (Foo, Bar) where
import GHC.Records (getField)
import Prelude
import HiddenInstancesA
