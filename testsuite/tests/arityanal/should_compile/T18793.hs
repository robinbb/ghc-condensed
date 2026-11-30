module T18793 where

import Prelude (fromInteger)

import Data.List (foldr)
import Data.Bool (otherwise)
import Data.Function (id, (.))
import Data.Ord (Ord((>)))
import Data.Int (Int)
import Prelude (Num(negate, (+)))

stuff :: Int -> [Int]
{-# NOINLINE stuff #-}
stuff !i = [i,i+1,i+2] -- The bang is so that we get a WW split

f :: Int -> Int
f = foldr k id (stuff 1)
  where
    k :: Int -> (Int -> Int) -> (Int -> Int)
    k i acc | i > 42    = acc . negate
            | otherwise = acc
