module Main where
import Data.Bool (Bool(True))
import System.IO (IO, putStrLn)
import Lib

main :: IO ()
main = putStrLn (g True)
