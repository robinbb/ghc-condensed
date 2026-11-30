{-# LANGUAGE Haskell2010 #-}
module Bug548 (WrappedArrow(..)) where

import GHC.Records (getField)

import Prelude

import Control.Applicative
