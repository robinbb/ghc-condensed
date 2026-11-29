module Main where

import Data.Function (($))
import Data.Int (Int)
import System.IO (IO, print, readLn)

import Data.Complex

main = do
    x <- readLn :: IO (Complex Int)
    print $ realPart x
