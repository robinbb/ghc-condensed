module B (someFunc) where

import System.IO (IO,
                  putStrLn)

import MyLib ()

someFunc :: IO ()
someFunc = putStrLn "someFunc"
