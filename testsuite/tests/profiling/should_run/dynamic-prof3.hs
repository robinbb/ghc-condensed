{-# LANGUAGE BangPatterns #-}
module Main where

import Prelude

import GHC.Profiling
import Control.Exception

main = do
  startHeapProfTimer
  let !t = [0..1000000]
  _ <- evaluate (length t)
  requestHeapCensus
  _ <- evaluate (length t)
  stopHeapProfTimer


