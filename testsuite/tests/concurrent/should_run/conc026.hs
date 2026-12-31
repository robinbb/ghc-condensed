-- test for blocking putMVar

import Prelude
import Control.Concurrent

main = do
  m <- newMVar ()
  _ <- forkIO (threadDelay 100000 >> takeMVar m)
  putMVar m ()  
