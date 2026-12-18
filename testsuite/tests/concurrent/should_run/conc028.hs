-- test tryPutMVar

import Control.Monad ((>>=), (>>))
import System.IO (print)
import Control.Concurrent

main = do
  m <- newMVar ()
  r <- tryPutMVar m ()
  print r
  takeMVar m
  r' <- tryPutMVar m ()
  print r'
