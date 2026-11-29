module Lib (hello) where

import System.IO (IO, putStrLn)

foreign export ccall "hello" hello :: IO ()

hello :: IO ()
hello = putStrLn "Hello!"
