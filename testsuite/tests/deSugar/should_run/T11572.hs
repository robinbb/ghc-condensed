{-# LANGUAGE BangPatterns #-}

module Main where

import System.IO (IO, print)
import Prelude (undefined)

main :: IO ()
main = let !_ = (undefined :: ()) in print 2
