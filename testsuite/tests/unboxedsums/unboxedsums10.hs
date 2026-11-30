{-# LANGUAGE UnboxedSums, MagicHash #-}

module Main where

import Control.Monad ((>>))
import Prelude (fromInteger)

import Data.Int (Int)
import System.IO (IO, print)
import Prelude (Num((*)))

type Ty = (# (Int -> Int) | (Int -> Int) #)

{-# NOINLINE apply #-}
apply :: Ty -> Int
apply (# f | #) = f 0
apply (# | f #) = f 1

main :: IO ()
main = do
  print (apply (# (\x -> x * 2) | #))
  print (apply (# | (\x -> x * 3) #))
