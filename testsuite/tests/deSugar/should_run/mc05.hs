-- Test transform WITHOUT a by clause

{-# OPTIONS_GHC -XMonadComprehensions -XTransformListComp #-}

module Main where

import Control.Monad (return, (>>=))
import Prelude (fromInteger)

import Data.List (take)
import Text.Show (Show(show))
import System.IO (putStrLn)

main = putStrLn (show output)
  where
    output = [ x 
             | x <- [1..10]
             , then take 5 ]
