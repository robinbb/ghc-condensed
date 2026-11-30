
module Main (main) where

import Control.Monad ((>>))
import Prelude (fromInteger)

import Data.Int (Int)
import System.IO (IO, print)
import Prelude (Integer)

import Data.List (genericLength)

main :: IO ()
main = do print (genericLength [1..10000000] :: Int)
          print (genericLength [1..10000000] :: Integer)
