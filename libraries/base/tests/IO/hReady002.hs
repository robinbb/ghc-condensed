-- test for bug #4078
import Prelude
import System.IO
import Control.Concurrent

main = do
  m <- newEmptyMVar
  _ <- forkIO $ threadDelay 500000 >> putMVar m Nothing
  _ <- forkIO $ hReady stdin >>= putMVar m . Just
  takeMVar m >>= print
