module Main where
import Prelude
xs = iterate (+1) 0
ten = xs !! 10
main = print ten
