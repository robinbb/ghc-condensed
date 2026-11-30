
module Main (main) where

import Control.Monad ((>>))
import Prelude (fromInteger)

import Data.Maybe (Maybe(Just))
import Data.Bool (Bool(True))
import Data.Char (Char)
import Data.Function (id, ($))
import Data.Int (Int)
import System.IO (IO, print)

main :: IO ()
main = do print $ f True
          print $ g 3
          print $ h 'a'

f :: a -> a
f x = x

g :: Int -> Int
g x = x

h :: Char -> Char
Just h = Just id
