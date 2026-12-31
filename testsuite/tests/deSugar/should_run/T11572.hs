{-# LANGUAGE BangPatterns #-}

module Main where

import Prelude

main :: IO ()
main = let !_ = (undefined :: ()) in print 2
