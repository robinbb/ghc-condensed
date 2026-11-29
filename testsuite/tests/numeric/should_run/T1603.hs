module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

main = print (syn [-1])

syn :: [Int] -> [Int]
syn (d:ds) = rem d 0x40000000 : syn ds
syn [] = []
