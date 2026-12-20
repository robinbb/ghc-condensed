module ParallelListComp where

import Data.Int (Int)
import Prelude (
                Num((+), fromInteger))

foo :: [Int]
foo = [x+y | x <- [1,2,3] | y <- [4,5,6]]
