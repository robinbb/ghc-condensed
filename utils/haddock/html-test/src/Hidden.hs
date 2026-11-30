{-# LANGUAGE Haskell2010 #-}
{-# OPTIONS_HADDOCK hide #-}

module Hidden where

import GHC.Records (getField)

import Prelude

hidden :: Int -> Int
hidden a = a
