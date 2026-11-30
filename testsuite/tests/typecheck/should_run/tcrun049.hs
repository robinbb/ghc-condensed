
{-# LANGUAGE UnboxedTuples #-}

module Main where

import Prelude (fromInteger)

import Data.Function (($))
import Data.Int (Int)
import System.IO (print)
import Prelude (Num((+)))

type T a = Int -> (# Int, Int #)

{-# NOINLINE f2 #-}
f2 :: T a -> T a
f2 t = \x -> case t x of _ -> (# 3,4 #) -- NB: wildcard has unboxed tuple type

main = print $ case f2 (\x -> (# x, x + 1 #)) 10 of (# y, z #) -> y + z