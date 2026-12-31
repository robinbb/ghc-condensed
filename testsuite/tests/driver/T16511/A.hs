module A (mainA) where

import Prelude

import B

mainA :: IO ()
mainA = do
    putStrLn "Hello"
    putStrLn name
