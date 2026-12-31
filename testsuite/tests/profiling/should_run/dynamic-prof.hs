{-# LANGUAGE BangPatterns #-}
module Main where

import Prelude

import GHC.Profiling
import Control.Exception

main = do
  let !t = [0..1000000]
  _ <- evaluate (length t)
  requestHeapCensus
  evaluate (length t)


