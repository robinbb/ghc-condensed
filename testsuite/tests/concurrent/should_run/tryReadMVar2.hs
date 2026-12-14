module Main where

import Prelude (fromInteger)

import Data.Function (($))

import Control.Concurrent
import Control.Monad

main = do
    m <- newEmptyMVar
    done <- newEmptyMVar
    let q = 200000
    _ <- forkIO (do mapM_ (\n -> putMVar m n) [1..q]; putMVar done ())
    _ <- forkIO (do replicateM_ q $ readMVar m; putMVar done ())
    _ <- forkIO (do replicateM_ q $ tryReadMVar m; putMVar done ())
    _ <- forkIO (do replicateM_ q $ takeMVar m; putMVar done ())
    replicateM_ 4 $ takeMVar done

