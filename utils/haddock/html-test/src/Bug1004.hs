{-# LANGUAGE Haskell2010 #-}
module Bug1004 (Product(..)) where

import GHC.Records (getField)

import Prelude

import Data.Functor.Product
