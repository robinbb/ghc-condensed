{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE Unsafe #-}

-- | A Safe module must not reach this one through its hs-boot file, which
-- has no mark and holds only a declaration that is safe in itself.
module BootSafety02 where

import Prelude
import System.IO.Unsafe (unsafePerformIO)
import BootSafety02_A (k)

g :: Int -> Int
g x = unsafePerformIO (return (if x == 0 then 0 else k (x - 1)))
