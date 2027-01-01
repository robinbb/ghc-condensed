{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE Trustworthy #-}

-- | The mark of this module's hs-boot file changes between two builds.
module BootSafety03 where

import Prelude
import System.IO.Unsafe (unsafePerformIO)
import BootSafety03_A (k)

g :: Int -> Int
g x = unsafePerformIO (return (if x == 0 then 0 else k (x - 1)))
