{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE Trustworthy #-}
{-# OPTIONS_GHC -Wunsafe #-}

-- | Trivial Unsafe Module
module UnsafeWarn04 where

import Prelude

import System.IO.Unsafe

f :: IO a -> a
f = unsafePerformIO

