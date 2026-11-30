{-# OPTIONS_GHC -fno-worker-wrapper #-}

module Test where

import Prelude (fromInteger)

import Data.Int (Int)
import Prelude (Num((+)))

f :: Int -> Int
f n = n+1
{-# NOINLINE f #-}
