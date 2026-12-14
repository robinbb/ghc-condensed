import Control.Monad ((>>), (>>=))
import Prelude (fromInteger)
import Data.Bool (Bool(False, True))
import Data.Function (($))
import Control.Monad (Monad(return), mapM_)
import System.IO (IO)
import Control.Concurrent
import Control.Concurrent.STM
import Debug.Trace

main :: IO ()
main = (`mapM_` [1..3]) $ \_ -> do
  traceEventIO "(((("

  x <- newTVarIO False

  _ <- forkIO $ atomically $ writeTVar x True

  traceEventIO "----"

  atomically $ do  -- hangs in the second iteration
    _ <- readTVar x
    writeTVar x True `orElse` return ()

  threadDelay 100000
  traceEventIO "))))"
