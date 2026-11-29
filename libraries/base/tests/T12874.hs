module Main where

import Data.Int (Int)
import Text.Read (Read, read)
import Text.Show (Show)
import System.IO (IO, print)

import Data.Proxy

main :: IO ()
main = print (read "Thing Proxy" :: Thing (Proxy Int))

data Thing a = Thing a
  deriving (Read,Show)
