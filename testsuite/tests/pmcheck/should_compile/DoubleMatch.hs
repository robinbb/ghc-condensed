{-# LANGUAGE CApiFFI, CPP #-}
{-# OPTIONS_GHC -Wincomplete-patterns #-}
{-# OPTIONS_GHC -fno-cse #-}
module DoubleMatch where

import Control.Monad ((>>=))
import Prelude (fromInteger)

import Control.Monad (Monad(return))
import Data.Int (Int)
import System.IO (IO)

data Handler = Default
             | Handler1

doingThing :: Handler -> IO Int
doingThing handler = do
  v <- case handler of
         Default -> return 0
         _other_Handler -> do
           asdf <- return 1
           let action = case handler of
                 Handler1 -> 1
           return action
  return v
