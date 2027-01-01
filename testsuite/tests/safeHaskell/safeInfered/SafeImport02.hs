{-# LANGUAGE GHC2021 #-}
{-# LANGUAGE Unsafe #-}
{-# OPTIONS_GHC -Wunsafe #-}
-- | A safe import of a Safe module is accepted beside a plain import of an
-- unsafe one, and -Wunsafe gives its reason once: GHC2021's
-- GeneralizedNewtypeDeriving ends inference before the imports are looked at.
module SafeImport02 where

import Prelude

import System.IO.Unsafe (unsafePerformIO)
import safe SafeImport02_A (a)

x :: Int
x = unsafePerformIO (return a)
