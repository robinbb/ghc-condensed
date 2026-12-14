module Main where

import Control.Monad ((>>=))
import Prelude (fromInteger)

import Data.Bool (Bool(False, True))
import Data.Function (($))
import Control.Monad (Monad(return, (>>)), (=<<))
import Data.Eq (Eq((==)))
import Prelude ((^))

import Control.Concurrent
import Control.Exception
import System.IO
import System.Exit
import System.Process
import GHC.Conc (threadStatus, ThreadStatus(..), BlockReason(..))
import GHC.IO.Handle.FD

main = do
  ecode <- waitForProcess =<< spawnProcess "mkfifo" ["fifo"]
  case ecode of
    ExitFailure _ -> putStrLn "mkfifo failed"
    ExitSuccess -> do
      passed <- newEmptyMVar
      opener <- forkIO $
        (openFileBlocking "fifo" WriteMode >> return ())
          `catch` \(e:: AsyncException) -> do
             if e == ThreadKilled then do
                putStrLn "openFileBlocking successfully interrupted"
                putMVar passed True
             else print e
             throwIO e
      let waitUntilBlocked = do
            st <- threadStatus opener
            case st of
              ThreadBlocked BlockedOnForeignCall -> return ()
              ThreadFinished -> return ()
              ThreadDied     -> return ()
              _              -> threadDelay 100 >> waitUntilBlocked
      waitUntilBlocked
      _ <- forkIO $ killThread opener
      _ <- forkIO $ do
             threadDelay (10^6)
             putStrLn "timeout!"
             putMVar passed False
      res <- readMVar passed
      case res of
        True -> exitSuccess
        False -> exitFailure
