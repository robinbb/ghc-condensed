module Main where

import Control.Monad ((>>=))
import Prelude (fromInteger)

import Control.Monad (Monad((>>)))
import Data.Int (Int)
import Prelude (error)

import Control.Concurrent

main = do
    m <- newEmptyMVar
    sync <- newEmptyMVar
    let f = readMVar m
    t1 <- forkIO (f >> error "FAILURE")
    t2 <- forkIO (f >> putMVar sync ())
    killThread t1
    putMVar m (0 :: Int)
    readMVar sync
