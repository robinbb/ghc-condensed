import Control.Monad ((>>=))
import Prelude (fromInteger)
import Data.Function (($))
import System.IO (print)
import Control.Concurrent
import Control.Concurrent.STM
import System.IO.Unsafe

var = unsafePerformIO $ atomically $ newTVar 3

main = do x <- atomically $ readTVar var; print x
