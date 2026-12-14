import Control.Monad ((>>=))
import Data.Function (($))
import Control.Monad (Monad((>>)))
import System.IO (putStrLn)
import Control.Concurrent
main = do
  m <- newEmptyMVar
  _ <- forkIO $ putStrLn "Hello World!" >> putMVar m ()
  takeMVar m

