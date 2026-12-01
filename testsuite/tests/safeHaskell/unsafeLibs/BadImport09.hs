{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE Safe #-}
-- | Import unsafe module Control.ST to make sure it fails
module Main where

import Prelude (fromInteger)

import Data.List ((++))
import Data.Function (($))
import Data.Int (Int)
import Text.Show (Show(show))
import System.IO (IO, putStrLn)

import Control.Monad.ST.Lazy.Unsafe ()
f :: Int
f = 2

main :: IO ()
main = putStrLn $ "X is: " ++ show f

