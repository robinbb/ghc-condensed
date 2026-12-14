import Control.Monad ((>>=), (>>))
import Data.Function (($))
import System.IO (print)
import Control.Concurrent
import Control.Exception

main = do
  -- stat -- main thread is not bound in GHCi
  m <- newEmptyMVar
  _ <- forkIO (do stat; putMVar m ())
  takeMVar m
  _ <- mask_ $ forkIO (do stat; putMVar m ())
  takeMVar m
  _ <- forkOS (do stat; putMVar m ())
  takeMVar m
  _ <- mask_ $ forkOS (do stat; putMVar m ())
  takeMVar m

stat = do
  x <- isCurrentThreadBound
  y <- getMaskingState
  print (x,y)
