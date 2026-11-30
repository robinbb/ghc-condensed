{-# LANGUAGE Haskell2010 #-}
module Bug310 ( type (-) ) where

import GHC.Records (getField)

import Prelude

import GHC.TypeLits
