{-# LANGUAGE Haskell2010 #-}
{-# language PatternSynonyms #-}
module Bug1067B ( pattern P ) where

import GHC.Records (getField)

import Prelude

import Bug1067A
