module A where

import Prelude (fromInteger)

import Data.Int (Int)

-- Don't inline otherwise A.o may not be needed by Main.o
{-# NOINLINE a #-}
a :: Int
a = 42

