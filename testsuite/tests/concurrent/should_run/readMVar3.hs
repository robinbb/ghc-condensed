module Main where

import Control.Monad ((>>=), (>>))
import Prelude (fromInteger)

import Data.Function (($))
import Control.Monad (Monad(return))
import Data.Int (Int)

import Control.Concurrent

-- example from
-- http://www.haskell.org/pipermail/glasgow-haskell-users/2008-November/015878.html

main = do
    m <- newMVar (0 :: Int)
    _ <- forkIO $ putMVar m 1
    yield
    _ <- readMVar m
    _ <- takeMVar m
    _ <- takeMVar m
    return ()
