{-# LANGUAGE MonadComprehensions #-}

-- !!! Parallel list comprehensions

module Main where

import Prelude
import Control.Monad (guard)
import Control.Monad.Zip (mzip)

f xs = [ (x,y) | x <- xs, x>3 | y <- xs ]

main = print (f [0..10])

