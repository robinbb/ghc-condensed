module Main where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Function (($))
import System.IO (IO)

import Control.Concurrent
import Control.Monad
import System.Posix

main :: IO ()
main = do
  void $ forkIO $ forever $ getGroupEntryForID 0
  void $ forkIO $ forever $ getGroupEntryForID 0
  threadDelay 3000000
