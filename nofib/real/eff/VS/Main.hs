module Main (main) where

import Control.Monad ((>>))
import Prelude (fromInteger)

import Data.Function (($))
import Data.Int (Int)
import System.IO (putStrLn)
import Prelude (Num((+)))

import EffBench
import Control.Exception.Base

n :: Int
n = 10000000

main = do

  putStrLn "VS"
  evaluate $ vrunState (times n $ (vmodify (+1))) 0

