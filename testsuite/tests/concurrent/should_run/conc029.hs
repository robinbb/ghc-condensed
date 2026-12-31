{-# LANGUAGE CPP #-}
module Main where

import Prelude

import Control.Concurrent

-- the BlockOnDeadMVar exception doesn't cause any output by default

main = do
  _ <- forkIO (do m <- newEmptyMVar; takeMVar m)
  print (sum [1..10000])
