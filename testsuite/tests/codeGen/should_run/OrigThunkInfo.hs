module Main where
import Prelude (fromInteger)
import Data.List (iterate, (!!))
import System.IO (print)
import Prelude (Num((+)))
xs = iterate (+1) 0
ten = xs !! 10
main = print ten
