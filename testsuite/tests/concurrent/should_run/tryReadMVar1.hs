module Main where

import Prelude

import Control.Concurrent

main = do
    m <- newMVar (0 :: Int)
    Just 0 <- tryReadMVar m
    _ <- takeMVar m
    Nothing <- tryReadMVar m
    return ()
