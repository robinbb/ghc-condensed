module B (someFunc) where

import Prelude

import MyLib ()

someFunc :: IO ()
someFunc = putStrLn "someFunc"
