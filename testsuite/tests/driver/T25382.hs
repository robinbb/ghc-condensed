module Main where

import Control.Monad ((>>=))

import Data.Function (($))
import Data.Int (Int)
import System.IO (IO, print, readLn)

import Data.Complex

main = do
    x <- readLn :: IO (Complex Int)
    print $ realPart x
