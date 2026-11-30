{-# language LinearTypes #-}

module T25428 where

import Prelude (fromInteger)

import Data.Int (Int)

f :: () %1 -> Int
f x = let !() = x in 0
