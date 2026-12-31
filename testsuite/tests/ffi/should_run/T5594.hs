module Lib (hello) where

import Prelude

foreign export ccall "hello" hello :: IO ()

hello :: IO ()
hello = putStrLn "Hello!"
