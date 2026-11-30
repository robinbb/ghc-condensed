{-# LANGUAGE MonadComprehensions #-}

-- !!! Parallel list comprehensions

module Main where

import Control.Monad (guard, return, (>>), (>>=))
import Control.Monad.Zip (mzip)
import Prelude (fromInteger)

import Data.Ord (Ord((>)))
import System.IO (print)

f xs = [ (x,y) | x <- xs, x>3 | y <- xs ]

main = print (f [0..10])

