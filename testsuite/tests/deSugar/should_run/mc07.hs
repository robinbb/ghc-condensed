-- Tests transform WITH a by clause

{-# OPTIONS_GHC -XMonadComprehensions -XTransformListComp #-}

module Main where

import Control.Monad (return, (>>=))
import Prelude (fromInteger)

import Data.Ord (Ord((<)))
import Text.Show (Show(show))
import System.IO (putStrLn)
import Prelude (Num((*), (+)))

import Data.List(takeWhile)

main = putStrLn (show output)
  where
    output = [ (x * 10) + y
             | x <- [1..4]
             , y <- [1..4]
             , then takeWhile by (x + y) < 4]
