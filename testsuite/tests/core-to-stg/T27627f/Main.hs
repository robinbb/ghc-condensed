module Main where

import Prelude (fromInteger)

import System.IO (IO, print)

import Caller
import Inst ()

main :: IO ()
main = print (a 1)
