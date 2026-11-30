module Main (main) where

import Control.Monad ((>>=), (>>))
import Prelude (fromInteger)

import Data.List (length)
import Data.Either (Either)
import Data.Function (($))
import System.IO (print)
import Prelude (Num((*)))

import GHC.Conc
import Control.Concurrent
import Control.Exception

main = do
  setAllocationCounter (10*1024)
  enableAllocationLimit

  -- alloc limit overflow while masked: should successfully print the
  -- result, and then immediately raise the exception
  r <- mask_ $ try $ print (length [1..100000])

  print (r :: Either SomeException ())
