{-# OPTIONS_GHC -cpp #-}
{-# LANGUAGE ForeignFunctionInterface #-}
module Main where

import Control.Monad ((>>), (>>=))
import Prelude (fromInteger)

import Data.Function (($))
import Data.Int (Int)
import System.IO (IO, putStrLn)

import Control.Concurrent

#if defined(mingw32_HOST_OS)
foreign import ccall safe "Sleep" _sleepBlock :: Int -> IO ()
sleepBlock n = _sleepBlock (n*1000)
#else
foreign import ccall safe "sleep" sleepBlock :: Int -> IO ()
#endif

main :: IO ()
main = do
  th <- newEmptyMVar
  _ <- forkIO $ do
          putStrLn "newThread started"
          sleepBlock 1
          putStrLn "newThread back again"
          putMVar th "1 sec later"
  threadDelay 200000  -- make sure the newly created thread is run.
  putStrLn "mainThread"
  x <- takeMVar th
  putStrLn x
  putStrLn "\nshutting down"
