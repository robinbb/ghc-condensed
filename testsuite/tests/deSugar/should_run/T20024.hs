module Main where
import Prelude (fromInteger)
import Data.Bool (Bool(False))
import System.IO (print)
main = let (x,_) | False = (1,2) in print x
