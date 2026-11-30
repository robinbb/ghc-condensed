module Main where

import Control.Monad ((>>=), (>>))
import Prelude (fromInteger)

import System.IO (putStr)

import GHC.Conc

-- Create a new TVar and never use it
main = do
  putStr "Before\n"
  t <- atomically ( newTVar 42 )
  putStr "After\n"
