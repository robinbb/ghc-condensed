module Main where

import Control.Monad ((>>), (>>=))

import Control.Monad (Monad(return))
import Data.Eq (Eq((==)))
import System.IO (putChar)

import Control.Concurrent

main = do
  c <- newChan
  let  writer = writeList2Chan c "Hello World\n"
  _ <- forkIO writer
  let  reader = do  char <- readChan c
                    if (char == '\n')
                        then return ()
                        else do putChar char; reader
  reader

