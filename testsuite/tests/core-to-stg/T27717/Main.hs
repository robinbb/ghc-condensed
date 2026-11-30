module Main where
import Prelude (fromInteger)
import Data.Int (Int)
import System.IO (IO, print)
import Mid
import Callee ()

main :: IO ()
main = print (g (1 :: Int))
