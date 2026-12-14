{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE Trustworthy #-}
{-# OPTIONS_GHC -Wtrustworthy-safe #-}
{-# OPTIONS_GHC -Wunsafe #-}

-- | Trivial Unsafe Module
module UnsafeWarn04 where

import System.IO (IO)

import System.IO.Unsafe

f :: IO a -> a
f = unsafePerformIO

