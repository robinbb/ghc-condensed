module Main where

import Prelude

import Control.Concurrent

main = do
  t <- forkOn 0 (return ())
  threadCapability t >>= print
  t' <- forkOn 1 (return ())
  threadCapability t' >>= print
