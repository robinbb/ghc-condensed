{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE Safe #-}
-- | Import unsafe module Debug.Trace to make sure it fails
module Main where

import Prelude (fromInteger)

import Data.List ((++))
import Data.Function (($))
import Data.Int (Int)
import Text.Show (Show(show))
import System.IO (IO, putStrLn)

import Debug.Trace

f :: Int
f = trace "What kind of swallow?" 2

main :: IO ()
main = putStrLn $ "X is: " ++ show f

