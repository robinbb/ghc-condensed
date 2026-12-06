module Main where
import Prelude (fromInteger)
import System.IO (print)
import Data.Foldable (null)
main = let (x,_) | null "x" = (1,2) in print x
