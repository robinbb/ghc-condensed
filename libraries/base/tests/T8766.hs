module Main where

import Prelude

main :: IO()
main = print $ length [1..(2^(20::Int)::Integer)]
