-- Test for bug #418

module Main where

import Control.Monad ((>>), (>>=))
import Prelude (fromInteger)

import Data.Function (($))
import System.IO (print)
import Prelude (Num((*)))

import Control.Concurrent
import System.IO.Unsafe (unsafeInterleaveIO)

main = do
    v <- newEmptyMVar
    a <- unsafeInterleaveIO (readMVar v)
    t <- forkIO (print a)
    threadDelay (100*1000)
    killThread t
    _ <- forkIO $ print a
    putMVar v ()

