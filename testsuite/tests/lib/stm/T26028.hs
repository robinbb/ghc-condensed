module Main where

import Prelude (fromInteger)

import Data.List (foldr1, replicate)
import Data.Maybe (Maybe(Just, Nothing), maybe)
import Data.Function (($), (.))
import Control.Monad (Monad((>>), (>>=)), mapM)
import Control.Applicative (Applicative(pure))
import Data.String (String)
import System.IO (IO, print)
import Prelude (Num((*)))

import GHC.Conc

forever :: IO String
forever = delay 10 >> forever

terminates :: IO String
terminates = delay 1 >> pure "terminates"

delay s = threadDelay (1000000 * s)

async :: IO a -> IO (STM a)
async a = do
  var <- atomically (newTVar Nothing)
  _ <- forkIO (a >>= atomically . writeTVar var . Just)
  pure (readTVar var >>= maybe retry pure)

main :: IO ()
main = do
  x <- mapM async $ terminates : replicate 50000 forever
  r <- atomically (foldr1 orElse x)
  print r
