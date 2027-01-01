{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE Trustworthy #-}

-- | The hs-boot file of this module is marked Safe, which the module is not.
module BootSafety01 where

import Prelude
import System.IO.Unsafe (unsafePerformIO)
import BootSafety01_A (k)

g :: Int -> Int
g x = unsafePerformIO (return (if x == 0 then 0 else k (x - 1)))
