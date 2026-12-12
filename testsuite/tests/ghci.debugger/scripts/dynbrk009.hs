{-# LANGUAGE MagicHash, BangPatterns #-}

import Prelude (fromInteger)
import GHC.Base

f :: Int -> Int# ->  Int#
f _ i = i

test = let !(I# i) = 3 in I# (f 2 i)