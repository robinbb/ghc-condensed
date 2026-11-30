{-# LANGUAGE UnboxedTuples #-}

module Main where

import Prelude (fromInteger)

import Data.Function (($))
import Data.Int (Int)
import System.IO (print)
import Prelude (Num((+)))

type T a = Int -> (# Int, Int #)

{-# NOINLINE g #-}
--g :: (# Int, Int #) -> (# Int, Int #)
g t =  case t of r -> (r :: (# Int, Int #)) 

{-# NOINLINE f #-}
f :: T a -> T a
f t = \x -> case t x of r -> r


main = print $ case f (\x -> g (# x, x + 1 #)) 10 of (# y, z #) -> y + z