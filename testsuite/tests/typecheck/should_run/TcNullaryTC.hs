
module Main where

import Prelude (fromInteger)

import Data.Function (id)
import Data.Int (Int)
import System.IO (print)
import Prelude (Num((+)))

class R where
  f :: Int -> Int
  g :: a -> a

instance R where
  f = (+1)
  g = id

main = print (g (f 0))
