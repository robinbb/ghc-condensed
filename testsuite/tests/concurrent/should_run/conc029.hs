{-# LANGUAGE CPP #-}
module Main where

import Control.Monad ((>>), (>>=))
import Prelude (fromInteger)

import Data.List (sum)
import System.IO (print)

import Control.Exception
import Control.Concurrent

-- the BlockOnDeadMVar exception doesn't cause any output by default

main = do
  forkIO (do m <- newEmptyMVar; takeMVar m)
  print (sum [1..10000])
