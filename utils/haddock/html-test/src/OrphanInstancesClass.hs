{-# LANGUAGE Haskell2010 #-}
module OrphanInstancesClass (AClass(..)) where

import GHC.Records (getField)

import Prelude

class AClass a where
  aClass :: a -> Int
