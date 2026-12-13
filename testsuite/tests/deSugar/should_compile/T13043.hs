{-# LANGUAGE BangPatterns #-}
module T13043 (foo, bar, SCServerState(..)) where

import Control.Monad ((>>))

import Data.Maybe (Maybe(Just, Nothing))
import Control.Monad (Monad(return, (>>=)))
import Data.Int (Int)
import System.IO (IO)
import Prelude (undefined)

import Data.IORef (IORef, readIORef, writeIORef)
import System.IO.Unsafe (unsafePerformIO)

{-# NOINLINE scServerState #-}
scServerState :: SCServerState
scServerState = unsafePerformIO (return undefined)

data SCServerState = SCServerState
     { scServer_socket :: IORef (Maybe Int)
     }

foo :: IO Int
foo = do
   let !_ = scServerState
   readIORef (scServer_socket scServerState) >>= \xs -> case xs of
      Nothing -> do
         s <- undefined
         writeIORef (scServer_socket scServerState) (Just s)
         return s
      Just s -> return s

bar :: IO ()
bar = do
   let !_ = scServerState
   return ()
