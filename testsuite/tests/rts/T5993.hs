import Prelude
import Control.Concurrent
main = do
  m <- newEmptyMVar
  _ <- forkIO $ putStrLn "Hello World!" >> putMVar m ()
  takeMVar m

