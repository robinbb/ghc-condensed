module Main where

import Prelude

test = seq (seq id (\a -> undefined a)) 

main = print (test [0])
