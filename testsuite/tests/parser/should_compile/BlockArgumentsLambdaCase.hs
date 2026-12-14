{-# LANGUAGE BlockArguments #-}

module BlockArgumentsLambdaCase where

import Data.Eq ((==))
import Prelude (fromInteger)

import Data.Maybe (Maybe(Just, Nothing))
import System.IO (IO, print)

import Control.Monad

foo' :: IO ()
foo' = do
  forM_ [Just 3, Nothing] \case
     Just 3 -> print 3
     _ -> print 5

  return ()
