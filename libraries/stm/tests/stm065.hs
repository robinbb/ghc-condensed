import Control.Monad ((>>=), (>>))
import Prelude (fromInteger)
import Data.Function (($))
import Control.Monad (Monad(return))
import System.IO (print)
import Control.Concurrent.STM

main = do
  x <- atomically $ do
         r <- newTVar []
         writeTVar r [2]
         writeTVar r [] `orElse` return ()
         readTVar r
  print x
