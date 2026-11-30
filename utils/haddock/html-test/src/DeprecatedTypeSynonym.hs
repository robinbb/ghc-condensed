{-# LANGUAGE Haskell2010 #-}

module DeprecatedTypeSynonym where

import GHC.Records (getField)

import Prelude

-- | some documentation
type TypeSyn = String
{-# DEPRECATED TypeSyn "TypeSyn" #-}

type OtherTypeSyn = String
{-# DEPRECATED OtherTypeSyn "OtherTypeSyn" #-}
