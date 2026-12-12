{-# OPTIONS_GHC -fforce-recomp -O2 -fmax-worker-args=1 #-}
module Lib where

import Data.Int (Int)
import Prelude (Num((+)))

foo :: (Int, Int) -> Int -> Int
foo (x, _) z = x+z
{-# NOINLINE foo #-}
