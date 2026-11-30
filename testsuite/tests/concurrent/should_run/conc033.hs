import Control.Monad ((>>=), (>>))
import Data.Either (Either)
import Data.Function (($))
import Control.Monad (Monad(return))
import System.IO (print)
import Control.Concurrent
import Control.Exception

-- !!! test that deadlock is raised as an exception properly
main = do
  r <- Control.Exception.try $ do
          m <- newEmptyMVar
          takeMVar m
          return ()
  print (r::Either SomeException ())
