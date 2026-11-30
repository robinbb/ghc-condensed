module Main where

import Prelude (fromInteger)

import Data.List (map, sum)
import Data.Function ((.))
import Data.Ord (Ord((>)))
import Data.Enum (Enum(enumFromTo))
import System.IO (IO, print)
import Prelude (Double, Floating(sqrt), Num((*)))

norm ::  [Double] -> Double
norm = sqrt . sum . map (\x -> x*x)
   
main :: IO ()
main = print (norm (enumFromTo 0 10000000) > 100) 
