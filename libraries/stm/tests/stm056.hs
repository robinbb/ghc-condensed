-- Exposed a bug in 6.4.1, fixed in rev. 1.16 of ghc/rts/Exception.cmm

import Prelude (fromInteger)
import Data.List (repeat)
import Data.Function (($))
import Data.Int (Int)
import System.IO (IO, putStrLn)
import Prelude (Integral(quot), Num((+)))
import Control.Concurrent
import Control.Concurrent.STM
import Control.Monad
import Control.Exception

inc :: TVar Int -> STM ()
inc tv = do
  v <- readTVar tv
  writeTVar tv (v + 1)

bad :: MVar () -> IO ()
bad m = handle (\(_ :: SomeException) -> putStrLn "bad" >> putMVar m ()) $ do
  _ <- evaluate (1 `quot` 0)
  return ()

main :: IO ()
main = do
  tv <- atomically (newTVar 0)
  m <- newEmptyMVar
  _ <- forkOS (sequence_ $ repeat $ atomically (inc tv))
  _ <- forkOS (bad m)
  takeMVar m
  threadDelay 100000 -- allow time for the exception to be printed

