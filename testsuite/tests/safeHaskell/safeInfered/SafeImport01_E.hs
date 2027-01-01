{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE Trustworthy, TemplateHaskell #-}
-- | The third such extension
module SafeImport01_E where

import Prelude

import safe SafeImport01_A (a)

x :: Int
x = a
