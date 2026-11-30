module Main where

import Control.Monad ((>>))
import Prelude (fromInteger)

import Data.Int (Int)
import Text.Read (Read, read)
import Text.Show (Show(show))
import System.IO (print, putStrLn)

data Hash = Hash { (#) :: Int }
  deriving (Show,Read)

main = do
  let h = Hash 3
      s = show h
      x = read s :: Hash
      y = show x
  print h
  putStrLn s
  print x
  putStrLn y
  let h' = Hash { (#) = 3 }
      s' = show h'
      x' = read s' :: Hash
      y' = show x'
  print h'
  putStrLn s'
  print x'
  putStrLn y'

