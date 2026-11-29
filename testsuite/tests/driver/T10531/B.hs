module B where

import System.IO (IO, putStrLn)

import A ()

main :: IO ()
main = putStrLn "B"
