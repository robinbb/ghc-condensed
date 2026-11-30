module Main where
import Prelude (fromInteger)
import Data.List (take)
import Text.Show (shows)
import System.IO (putStr)
import Signal
import Bit

main = putStr test

test = stest

type B =  Stream Bit

stest = take 80 (shows z "\n")
  where z = one :: B
