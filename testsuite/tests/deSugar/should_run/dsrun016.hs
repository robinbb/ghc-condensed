-- Tests grouping WITH a using clause but WITHOUT a by clause

{-# OPTIONS_GHC -XTransformListComp #-}

module Main where

import Prelude

import Data.List(inits)

main = putStrLn (show output)
  where
    output = [ x
             | _ <- [1..3]
             , x <- "hello"
             , then group using inits ]
