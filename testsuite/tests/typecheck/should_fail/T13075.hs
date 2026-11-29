{-# LANGUAGE BangPatterns #-}

module Main where

import Data.Maybe (Maybe(Just, Nothing))
import System.IO (putStrLn)

!(Just x) = Nothing

main = putStrLn "hi there!"
