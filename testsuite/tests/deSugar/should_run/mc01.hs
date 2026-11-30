-- Transformation and grouping stress test

{-# OPTIONS_GHC -XMonadComprehensions -XTransformListComp #-}

module Main where

import Control.Monad (fmap, return, (>>=))
import Prelude (fromInteger)

import Data.List (map, replicate, sum, take, (++))
import Data.Function (const)
import Control.Monad (Monad((>>)))
import Text.Show (Show(show))
import System.IO (putStrLn)

import GHC.Exts(sortWith, the, groupWith)

employees = [ ("Simon", "MS", 80)
            , ("Erik", "MS", 100)
            , ("Phil", "Ed", 40)
            , ("Gordon", "Ed", 45)
            , ("Paul", "Yale", 60) ]

main = putStrLn (show can_still_use_group_function) >> putStrLn (show output)
  where
    output = [ (the dept, map sum salary, (show x) ++ " and " ++ (show y)) 
             | (name, dept, salary) <- employees
             , then group by dept using groupWith
             , x <- [1, 2, 3]
             , y <- [4, 5, 6]
             , then sortWith by sum salary
             , then take 4
             , then group using replicate 2 ]
    group = const "my group function called!"
    can_still_use_group_function = group "Mississippi"
