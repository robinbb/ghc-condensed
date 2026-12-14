{-# OPTIONS_GHC -cpp #-}
{-# LANGUAGE ForeignFunctionInterface #-}
module Main where

import Control.Monad ((>>=))
import Prelude (fromInteger)

import Data.List ((++))
import Data.Function (($))
import Control.Monad (Monad((>>)))
import Data.Int (Int)
import Text.Show (Show(show))
import System.IO (IO, putStrLn)

import Control.Concurrent

haskellFun :: Int -> IO ()
haskellFun c = putStrLn ("Haskell: " ++ show c)

foreign export ccall "hFun"  haskellFun :: Int -> IO ()
foreign import ccall safe "hFun"  hFun :: Int -> IO ()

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
          sleepBlock 2
          putStrLn "newThread back again"
          putMVar th "2 secs later"
  threadDelay 500000 >> putStrLn "mainThread"
        -- this will not be blocked in the threaded RTS
  _ <- forkIO $ (hFun 2)
        -- neither will this
  x <- takeMVar th
  putStrLn x
  putStrLn "\nshutting down"
