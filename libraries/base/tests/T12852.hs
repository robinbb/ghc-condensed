import Control.Monad ((>>=), (>>))
import Prelude (fromInteger)
import Data.Bool (Bool(False, True))
import Data.Function (const, ($))
import Data.Functor (Functor(fmap))
import Control.Monad (Monad(return))
import System.IO (print)
import GHC.Conc
import System.Posix.IO

main = do
  (rfd,wfd) <- createPipe
  (waitread, unregister) <- threadWaitReadSTM rfd
  unregister
  result0 <- atomically $ (fmap (const False) waitread) `orElse` return True
  print result0
  _ <- fdWrite wfd "test"
  threadDelay 20000
  result1 <- atomically $ (fmap (const False) waitread) `orElse` return True
  print result1
  (waitread1, _) <- threadWaitReadSTM rfd
  threadDelay 20000
  result2 <- atomically $ (fmap (const True) waitread1) `orElse` return False
  print result2
