module B where

import System.IO (IO, putStrLn)

import A (message)

main :: IO ()
main = do
    putStrLn message
