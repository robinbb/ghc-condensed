module Main where

import Control.Monad ((>>))
import Prelude (fromInteger)

import Control.Monad (Monad(return, (>>=)))
import System.IO (print)

import Control.Concurrent

main = do
  t <- forkIO (return ())
  threadCapability t >>= print
  t' <- forkOn 0 (return ())
  threadCapability t' >>= print
  t'' <- forkOn 1 (return ())
  threadCapability t'' >>= print
