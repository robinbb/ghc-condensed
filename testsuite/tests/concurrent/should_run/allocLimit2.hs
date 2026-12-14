module Main (main) where

import Control.Monad ((>>=))
import Prelude (fromInteger)

import Data.List (length)
import Data.Maybe (Maybe(Just))
import Data.Either (Either(Left))
import Control.Monad (Monad(return, (>>)))
import System.IO (print)
import Prelude (Num((*)))

import GHC.Conc
import Control.Concurrent
import Control.Exception
import System.Exit

main = do
  m <- newEmptyMVar
  let action =  do setAllocationCounter (10*1024)
                   enableAllocationLimit
                   print (length [1..])
  _ <- forkFinally action (putMVar m)
  r <- takeMVar m
  case r of
    Left e | Just AllocationLimitExceeded <- fromException e -> return ()
    _ -> print r >> exitFailure
