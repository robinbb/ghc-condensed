-- [ ghc-Bugs-1249226 ] runInteractiveProcess and closed stdin.
-- Fixed in rev  1.9 of fptools/libraries/base/cbits/runProcess.c

-- This test doesn't work in GHCi, because FD 0 gets re-allocated to
-- the IO manager pipe, which isn't set to non-blocking mode, and the
-- interactive prompt ends up blocking on a read from this descriptor.

import Data.List (length)
import Data.Maybe (Maybe(Nothing))
import Control.Monad (Monad(return, (>>), (>>=)))
import Prelude (seq)
import System.IO
import Control.Concurrent
import System.Process

main = do
  hClose stdin -- everything works as expected if the handle isn't closed.
  putStrLn "Running cat ..."
  (inp, out, err, _) <- runInteractiveProcess "cat" [] Nothing Nothing
  _ <- forkIO (hPutStrLn inp "foo" >> hClose inp)
  mout <- newEmptyMVar
  merr <- newEmptyMVar
  _ <- forkIO (hGetContents out >>= \s -> length s `seq` putMVar mout s)
  _ <- forkIO (hGetContents err >>= \s -> length s `seq` putMVar merr s)
  -- Don't want to deal with waitForProcess and -threaded right now.
  takeMVar mout >>= putStrLn
  takeMVar merr >>= putStrLn
  return ()
