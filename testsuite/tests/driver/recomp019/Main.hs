module Main where

import Data.Function (($))
import Text.Show (Show(show))
import System.IO (putStrLn)
import Prelude (Num((+)))

import qualified B
import qualified C

main = putStrLn $ show $ B.x + C.x
