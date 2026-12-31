module Main where

import Prelude

import B

main :: IO ()
main = case g MkT of
  MkT -> print ()
