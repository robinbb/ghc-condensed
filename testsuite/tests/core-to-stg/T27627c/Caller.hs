module Caller where

import Prelude (fromInteger)

import Data.Int (Int)
import Prelude (Num((+)))

import Callee

{-# NOINLINE a #-}
a :: UC (UC (TC t)) => t -> Int
a x = b x + 1
