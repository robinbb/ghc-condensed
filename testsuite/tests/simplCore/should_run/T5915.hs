module Main where

import Prelude (fromInteger)

import Data.Function (id)
import System.IO (print)
import Prelude (seq, undefined)

test = seq (seq id (\a -> undefined a)) 

main = print (test [0])
