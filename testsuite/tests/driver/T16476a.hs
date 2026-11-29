module Main where

import System.IO (IO, putStrLn)

main :: IO ()
main = do
#if defined(TEST)
    putStrLn "hello"
#endif
    putStrLn "world"
