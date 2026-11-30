{-# LANGUAGE TemplateHaskell #-}

module Main where

import Control.Monad ((>>))
import Prelude (fromInteger)

import Data.Function (($))
import Data.Eq (Eq((==)))
import Text.Show (Show(show))
import System.IO (putStrLn)
import Prelude (Integral(mod))

list = [ (x,y) | x <- [1..10], x `mod` 2 == 0 | y <- [2,6..50] ]

list' = $( [| [ (x,y) | x <- [1..10], x `mod` 2 == 0 | y <- [2,6..50] ] |] )

main = do putStrLn (show list)
          putStrLn (show list')
          putStrLn $ show (list == list')