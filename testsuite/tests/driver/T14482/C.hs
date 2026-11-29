module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

import A
import B

data C = C A
data D = D B

main :: IO ()
main = putStrLn ""
