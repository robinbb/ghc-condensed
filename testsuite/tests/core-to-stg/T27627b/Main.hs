module Main where

import Prelude (fromInteger)

import Data.Int (Int)
import System.IO (IO, print)

import Callee
import Caller

main :: IO ()
main = print (a (MkId 3 :: Id Int))
