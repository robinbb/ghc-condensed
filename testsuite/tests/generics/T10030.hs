module Main where

import Data.Maybe (Maybe(Just))
import Data.Bool (Bool(True))
import Data.Function (($))
import System.IO (putStrLn)

import GHC.Generics

main = do
  putStrLn $ packageName $ from $ Just True
  putStrLn $ packageName $ from $ True
