-- Tests grouping WITH a by clause

{-# OPTIONS_GHC -XMonadComprehensions -XTransformListComp #-}

module Main where

import Control.Monad (fmap, return, (>>=))
import Prelude (fromInteger)

import Data.List (sum)
import Text.Show (Show(show))
import System.IO (putStrLn)

import GHC.Exts(the, groupWith)

main = putStrLn (show output)
  where
    output = [ (the dept, sum salary, name) 
             | (dept, salary, name) <- [("A", 1, "Bob"), ("B", 2, "Fred"), ("A", 5, "Jim"), ("A", 9, "Jim")]
             , then group by dept using groupWith]
