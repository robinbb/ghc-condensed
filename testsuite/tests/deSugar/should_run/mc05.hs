-- Test transform WITHOUT a by clause

{-# OPTIONS_GHC -XMonadComprehensions -XTransformListComp #-}

module Main where

import Prelude

main = putStrLn (show output)
  where
    output = [ x 
             | x <- [1..10]
             , then take 5 ]
