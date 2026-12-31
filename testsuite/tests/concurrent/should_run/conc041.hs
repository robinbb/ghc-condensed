module Main where

import Prelude

import GHC.Conc

-- Create a new TVar and never use it
main = do
  putStr "Before\n"
  _ <- atomically ( newTVar 42 )
  putStr "After\n"
