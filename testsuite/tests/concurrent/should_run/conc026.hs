-- test for blocking putMVar

import Control.Monad ((>>=))
import Prelude (fromInteger)
import Control.Monad (Monad((>>)))
import Control.Concurrent

main = do
  m <- newMVar ()
  _ <- forkIO (threadDelay 100000 >> takeMVar m)
  putMVar m ()  
