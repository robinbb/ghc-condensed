module Lib (m) where

import Prelude (fromInteger)

import Data.List (sum)
import Data.Function (($))
import Control.Monad (Monad(return, (>>)))
import Data.Int (Int)
import System.IO (IO)
import Prelude (userError)

import Control.Exception

throws :: IO ()
throws = throwIO (userError "What")
{-# NOINLINE throws #-}

bigDeadAction :: IO Int
bigDeadAction = return $ sum $ [0..999]
{-# NOINLINE bigDeadAction #-}

m :: IO Int
m = throws >> bigDeadAction
