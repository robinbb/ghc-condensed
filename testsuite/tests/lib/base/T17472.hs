module Main where

import Prelude (fromInteger)

import Data.Function (($))
import System.IO (IO, print)

import Data.Ord
import Data.Functor.Classes

-- Should print GT
main :: IO ()
main = print $ compare1 (Down 1) (Down 2)
