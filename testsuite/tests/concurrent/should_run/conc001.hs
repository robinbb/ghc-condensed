module Main where

import Prelude

import Control.Concurrent

-- two processes, one MVar communication.

main = do
  s <- newEmptyMVar
  let
    write = do
        putMVar s "hello world\n"

  _ <- forkIO write
  str <- takeMVar s
  putStr str
