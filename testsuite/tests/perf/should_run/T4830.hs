-- Compile with O2; SpecConstr should fire nicely
-- and eliminate all allocation in inner loop

module Main where

import Data.Eq ((==))
import Prelude (fromInteger)

import Data.Maybe (Maybe(Just, Nothing))
import Data.Bool (otherwise)
import Data.Ord (Ord((<=)))
import Data.Int (Int)
import System.IO (print)
import Prelude (Double, Num((+), (-)), seq)

foo :: Int -> Maybe (Double,Double) -> Double
foo _ Nothing      = 0
foo 0 (Just (x,y)) = x+y
foo n (Just (x,y)) = let r = f x y in r `seq` foo (n-1) (Just r)
  where
    f x' y' | x' <= y'    = (x',y')
          | otherwise = (y',x')

main = print (foo 1000000 (Just (1,2)))

