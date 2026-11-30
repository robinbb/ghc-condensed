-- !!! tests stack stubbing: if "f" doesn't stub "ns",
-- !!! the program has a space leak.

module Main where

import Prelude (fromInteger)

import Data.List (last, repeat, take)
import Data.Bool (Bool(True))
import System.IO (putStr)

main = f (putStr "a")
         (take 1000000 (repeat True))
         (putStr "b")

f a ns b = if last ns then a else b
