{-# LANGUAGE UnboxedTuples #-}

module Main where

import Prelude (fromInteger)

import Data.Int (Int)
import System.IO (print)
import Prelude (Num((+)), seq)

import Debug.Trace

{-# NOINLINE f #-}
f :: a -> b -> (# a,b #)
f x y = x `seq` y `seq` (# x,y #)

g :: Int -> Int -> Int
g v w = case f v w of
          (# a,b #) -> a+b

main = print (g (trace "one" 1) (trace "two" 2))
-- The args should be evaluated in the right order!
