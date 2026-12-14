{-# LANGUAGE Haskell2010 #-}
{-# OPTIONS_GHC -Wsafe #-}
{-# OPTIONS_GHC -Wunsafe #-}

-- | Trivial Unsafe Module
module UnsafeWarn01 where

import System.IO (IO)

import System.IO.Unsafe

f :: IO a -> a
f = unsafePerformIO

