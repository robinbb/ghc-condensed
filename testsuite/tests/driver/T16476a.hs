module Main where

import Control.Monad ((>>))

import System.IO (IO, putStrLn)

main :: IO ()
main = do
#if defined(TEST)
    putStrLn "hello"
#endif
    putStrLn "world"
