module Main (main) where

import Data.List (length)
import System.IO (print)
import Prelude (Num((*)))

import GHC.Conc

main = do
  setAllocationCounter (10*1024)
  enableAllocationLimit
  print (length [1..])

