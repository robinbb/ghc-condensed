module Main where

import Data.Eq ((==))
import Control.Monad ((>>=))
import Prelude (fromInteger)

import Data.List ((++))
import Data.Function (($))
import Control.Monad (Monad((>>)))
import Data.Int (Int)
import Text.Show (Show(show))
import System.IO (putStr)
import Prelude (Num((+)))

import Control.Concurrent
import Control.Exception
--import GlaExts

data Result = Died SomeException | Finished

-- Test stack overflow catching.  Should print "Died: stack overflow".

stackoverflow :: Int -> Int
stackoverflow 0 = 1
stackoverflow n = n + stackoverflow n

main = do
  let x = stackoverflow 1
  result <- newEmptyMVar
  _ <- forkIO $ Control.Exception.catch (evaluate x >> putMVar result Finished) $
                          \e -> putMVar result (Died e)
  res <- takeMVar result
  case res of
        Died e -> putStr ("Died: " ++ show e ++ "\n")
        Finished -> putStr "Ok.\n"
