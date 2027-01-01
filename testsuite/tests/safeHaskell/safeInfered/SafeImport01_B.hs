{-# LANGUAGE GHC2021 #-}
{-# LANGUAGE Trustworthy #-}
-- | GHC2021 turns GeneralizedNewtypeDeriving on
module SafeImport01_B where

import Prelude

import safe SafeImport01_A (a)

x :: Int
x = a
