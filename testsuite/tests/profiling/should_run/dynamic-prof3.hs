{-# LANGUAGE BangPatterns #-}
module Main where

import Control.Monad ((>>))
import Prelude (fromInteger)

import Data.List (length)

import GHC.Profiling
import Control.Exception

main = do
  startHeapProfTimer
  let !t = [0..1000000]
  evaluate (length t)
  requestHeapCensus
  evaluate (length t)
  stopHeapProfTimer


