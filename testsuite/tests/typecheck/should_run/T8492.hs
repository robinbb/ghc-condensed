module Main where

import Prelude (fromInteger)

import Data.Bool (Bool)
import Data.Function (($))
import Data.Eq (Eq((==)))
import Data.Int (Int)
import System.IO (print)

x :: ((->) Int) Bool
x = (==0)

main = print $ x 0
