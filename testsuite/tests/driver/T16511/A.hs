module A (mainA) where

import System.IO (IO, putStrLn)

import B

mainA :: IO ()
mainA = do
    putStrLn "Hello"
    putStrLn name
