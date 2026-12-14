{-# LANGUAGE BlockArguments #-}

module BlockArguments where

import Prelude (fromInteger)

import Data.Bool (Bool(True))
import System.IO (IO, print)

import Control.Monad

foo :: IO ()
foo = when True do
  return ()

foo' :: IO ()
foo' = do
  forM_ [1 .. 10] \x ->
     print x

  forM_ [1 .. 10] \x -> do
     print x
     print x

  return ()

foo'' :: IO ()
foo'' = when
  do True
  do return ()
