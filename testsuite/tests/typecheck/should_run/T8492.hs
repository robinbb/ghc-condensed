module Main where

import Prelude

x :: ((->) Int) Bool
x = (==0)

main = print $ x 0
