{-# LANGUAGE Haskell2010 #-}

module Bug992 where

import GHC.Records (getField)

import Prelude

import Data.Kind (Type)

data K (m :: Type -> Type) = K
