module Main where

import Control.Monad ((>>))
import Prelude (fromInteger)

import Data.Bounded (Bounded(maxBound))
import Data.Int (Int)
import System.IO (print)
import Prelude (RealFloat(scaleFloat))

main = do
  print (scaleFloat 30000 1)
  print (scaleFloat (maxBound :: Int) 1)
