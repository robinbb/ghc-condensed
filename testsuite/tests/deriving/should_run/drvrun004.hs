module Main where

import Control.Monad ((>>))
import Prelude (fromInteger)

import Data.Int (Int)
import Text.Read (Read, read)
import Text.Show (Show(show))
import System.IO (print)

data Hash = Hash{ (#) :: Int }
 deriving (Show, Read)

main =
  do print s
     print (read s :: Hash)
 where
  s = show (Hash 3)
