module Main where

import Prelude (fromInteger)

import Data.List ((++))
import Text.Show (Show(show))
import System.IO (print)

import B

main = print ("hello world" ++ show (f 42))
