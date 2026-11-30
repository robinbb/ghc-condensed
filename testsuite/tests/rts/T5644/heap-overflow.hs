module Main where

import Control.Monad ((>>))

import Util
import ManyQueue

main = do
  runTest testManyQueue'1P3C 
  runTest testManyQueue'1P1C 
