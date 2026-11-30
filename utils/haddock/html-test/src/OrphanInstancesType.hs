{-# LANGUAGE Haskell2010 #-}
module OrphanInstancesType (AType(..)) where

import GHC.Records (getField)

import Prelude

data AType = AType Int
