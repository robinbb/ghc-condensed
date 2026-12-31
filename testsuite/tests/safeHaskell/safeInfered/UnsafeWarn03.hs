{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE Trustworthy #-}
{-# OPTIONS_GHC -Wsafe #-}
{-# OPTIONS_GHC -Wunsafe #-}

-- | Trivial Unsafe Module
module UnsafeWarn03 where

import Prelude

import System.IO.Unsafe

f :: IO a -> a
f = unsafePerformIO

