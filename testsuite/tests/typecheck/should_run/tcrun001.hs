-- !! Test for (->) instances

module Main where

import Prelude (fromInteger)

import Data.Function ((.))
import Data.Int (Int)
import System.IO (print)
import Prelude (Num((+)))

class Flob k where
  twice :: k a a  -> k a a

instance Flob (->) where
  twice f = f . f

inc :: Int -> Int
inc x = x+1

main = print (twice inc 2)


