module Stm065 (main) where

import Control.Monad ((>>=), (>>))
import Prelude (fromInteger)

import Data.List (null)
import Data.Function (($))
import Control.Monad (Monad(return), MonadFail(fail))
import Text.Show (Show(show))
import System.IO (IO)
import Prelude (Integer)

import           Control.Concurrent.STM
import           Control.Monad          (unless)

main :: IO ()
main = do
  x <- atomically $ do
         r <- newTVar []
         writeTVar r [2 :: Integer]
         writeTVar r [] `orElse` return ()
         readTVar r

  unless (null x) $ do
    fail (show x)
