{-# OPTIONS_GHC -Wno-redundant-constraints #-}

module Simple24 where

import Prelude

import Data.Kind (Type)

linear :: HasTrie (Basis v) => (Basis v, v)
linear =  basisValue
 
class HasTrie a where
 
type family Basis u :: Type
 
basisValue :: (Basis v,v)
basisValue = error "urk"
