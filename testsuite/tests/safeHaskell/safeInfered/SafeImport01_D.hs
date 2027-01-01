{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE Trustworthy, DerivingVia #-}
-- | An older edition with an extension that ends inference
module SafeImport01_D where

import Prelude

import safe SafeImport01_A (a)

x :: Int
x = a
