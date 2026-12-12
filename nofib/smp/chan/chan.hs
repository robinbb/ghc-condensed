-- benchmarks communication on Chan
--
-- This is a synthetic benchmark that is sensitive to scheduler
-- behaviour.  In GHC 6.12 and earlier we triggered a context switch
-- shortly after waking up a thread, whereas in 6.14 and later we
-- stopped doing that.  This benchmark performs worse with 6.14
-- becauuse not doing the context switch allows a lot of data to build
-- up in the Chan, making GC expensive.

import Prelude (fromInteger)
import Data.Function (($))
import Text.Read (read)
import Control.Concurrent
import System.Environment
import Control.Monad

main = do
  [n] <- fmap (fmap read) getArgs
  c <- newChan
  m <- newEmptyMVar
  _ <- forkIO $ forM_ [1..n] $ \i -> writeChan c i
  _ <- forkIO $ do forM_ [1..n] $ \_ -> readChan c; putMVar m ()
  takeMVar m

