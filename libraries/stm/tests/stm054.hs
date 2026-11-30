-- !!! testing newTVarIO

import Control.Monad ((>>=))
import Prelude (fromInteger)
import Data.Function (($))
import System.IO (print)
import Control.Concurrent
import Control.Concurrent.STM
import System.IO.Unsafe

var = unsafePerformIO $ newTVarIO 3

main = do x <- atomically $ readTVar var; print x
