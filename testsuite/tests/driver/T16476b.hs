module Main where

import Prelude

main :: IO ()
main = do
#if defined(TEST)
    putStrLn "hello"
#endif
    putStrLn "world"
