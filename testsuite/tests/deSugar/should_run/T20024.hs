module Main where
import Data.Bool (Bool(False))
import System.IO (print)
main = let (x,y) | False = (1,2) in print x
