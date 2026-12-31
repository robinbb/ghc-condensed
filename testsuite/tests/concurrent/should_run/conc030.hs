{-# LANGUAGE CPP #-}
module Main where

import Prelude hiding (id)

import Control.Concurrent

-- the ThreadKilled exception doesn't cause any output by default

main = do
  m <- newEmptyMVar
  id <- forkIO (takeMVar m)
  yield
  killThread id
  putMVar m ()
  print (sum [1..50000])
