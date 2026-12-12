
module Thread (threadTesting1) where

import Data.Eq ((==))
import Control.Monad ((>>), (>>=))
import Prelude (fromInteger)
import Prelude (error)

import Control.Monad (Monad(return))
import Data.Int (Int)
import System.IO (IO)

import Control.Concurrent
import Stream
import Converter

threadTesting1 :: Gray -> Gray -> IO Int
threadTesting1 xs ys = do
                    m <- newEmptyMVar
                    c1 <- forkIO (t1 m xs ys)
                    c2 <- forkIO (t2 m xs ys)
                    c3 <- forkIO (t3 m xs ys)
                    c4 <- forkIO (t4 m xs ys)
                    c5 <- forkIO (t5 m xs ys)
                    c6 <- forkIO (t6 m xs ys)
                    c7 <- forkIO (t7 m xs ys)
                    c8 <- forkIO (t8 m xs ys)
                    c9 <- forkIO (t9 m xs ys)
                    c <- takeMVar m
                    killThread c1
                    killThread c2
                    killThread c3
                    killThread c4
                    killThread c5
                    killThread c6
                    killThread c7
                    killThread c8
                    killThread c9
                    return c








t1 :: MVar Int -> Stream -> Stream -> IO()
t1 m (0:0:_) (0:0:_) = putMVar m 101
t1 m (0:0:_) (0:1:_) = putMVar m 102
t1 m (0:0:_) (1:0:_) = putMVar m 103
t1 m (0:0:_) (1:1:_) = putMVar m 104

t1 m (0:1:_) (0:0:_) = putMVar m 201
t1 m (0:1:_) (0:1:_) = putMVar m 202
t1 m (0:1:_) (1:0:_) = putMVar m 203
t1 m (0:1:_) (1:1:_) = putMVar m 204

t1 m (1:0:_) (0:0:_) = putMVar m 103
t1 m (1:0:_) (0:1:_) = putMVar m 104
t1 m (1:0:_) (1:0:_) = putMVar m 101
t1 m (1:0:_) (1:1:_) = putMVar m 102


t1 m (1:1:_) (0:0:_) = putMVar m 203
t1 m (1:1:_) (0:1:_) = putMVar m 204
t1 m (1:1:_) (1:0:_) = putMVar m 201
t1 m (1:1:_) (1:1:_) = putMVar m 202
t1 _ _ _ = error "t1: unexpected arguments"


t2 :: MVar Int -> Stream -> Stream -> IO()
t2 m (0:0:_) (_:1:0:_) = putMVar m 30
t2 m (1:0:_) (_:1:0:_) = putMVar m 31
t2 m (0:1:_) (_:1:0:_) = putMVar m 60
t2 m (1:1:_) (_:1:0:_) = putMVar m 61
t2 _ _ _ = yield


t3 m (0:0:_) (0:_:1:_) = putMVar m 40
t3 m (1:0:_) (1:_:1:_) = putMVar m 40
t3 m (0:0:_) (1:_:1:_) = putMVar m 41
t3 m (1:0:_) (0:_:1:_) = putMVar m 41

t3 m (0:1:_) (0:_:1:_) = putMVar m 50
t3 m (1:1:_) (1:_:1:_) = putMVar m 50
t3 m (0:1:_) (1:_:1:_) = putMVar m 51
t3 m (1:1:_) (0:_:1:_) = putMVar m 51
t3 _ _ _ = yield

t4 m (0:_:1:_) (0:0:_) = putMVar m 70
t4 m (1:_:1:_) (1:0:_) = putMVar m 70
t4 m (1:_:1:_) (0:0:_) = putMVar m 70
t4 m (0:_:1:_) (1:0:_) = putMVar m 70
t4 m (0:_:1:_) (0:1:_) = putMVar m 70
t4 m (1:_:1:_) (1:1:_) = putMVar m 70
t4 m (1:_:1:_) (0:1:_) = putMVar m 70
t4 m (0:_:1:_) (1:1:_) = putMVar m 70
t4 _ _ _ = yield


t5 m (_:1:0:_) (0:0:_) = putMVar m 70
t5 m (_:1:0:_) (1:0:_) = putMVar m 70
t5 m (_:1:0:_) (0:1:_) = putMVar m 70
t5 m (_:1:0:_) (1:1:_) = putMVar m 70
t5 _ _ _ = yield

t6 m (0:_:1:_) (0:_:1:_) = putMVar m 80
t6 m (1:_:1:_) (1:_:1:_) = putMVar m 80
t6 m (0:_:1:_) (1:_:1:_) = putMVar m 81
t6 m (1:_:1:_) (0:_:1:_) = putMVar m 81
t6 _ _ _ = yield

t7 m (0:_:1:_) (_:1:0:_) = putMVar m 90
t7 m (1:_:1:_) (_:1:0:_) = putMVar m 91
t7 _ _ _ = yield

t8 m (_:1:0:_) (_:1:0:_) = putMVar m 100
t8 _ _ _ = yield

t9 m (_:1:0:_) (0:_:1:_) = putMVar m 70
t9 m (_:1:0:_) (1:_:1:_) = putMVar m 70
t9 _ _ _ = yield
