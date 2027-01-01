{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE Trustworthy #-}

-- | This module is Trustworthy for a reason. Its hs-boot file carries the
-- same mark and holds only safe declarations, and is accepted.
module TrustworthySafe04 where

import Prelude
import System.IO.Unsafe (unsafePerformIO)
import TrustworthySafe04_A (k)

g :: Int -> Int
g x = unsafePerformIO (return (if x == 0 then 0 else k (x - 1)))
