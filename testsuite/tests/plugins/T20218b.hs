module Main where

import Control.Monad ((>>))
import Prelude (fromInteger)

import Control.Monad (Monad(return))
import Data.Int (Int)
import System.IO (print)
import Prelude (Num((+)))

{-# NOINLINE wiz #-}
wiz :: Int -> Int
wiz x = x + 10

main = do
  print (wiz 5)
  return ()
