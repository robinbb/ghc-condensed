module Main where

import Data.Function (($))
import System.IO (putStrLn)

import T22042a

main = do
  putStrLn (foo $ SC A B C)
