module Main where

import System.IO (IO, print)

import B

main :: IO ()
main = case g MkT of
  MkT -> print ()
