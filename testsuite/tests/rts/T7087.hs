import Control.Monad ((>>=))
import Data.Function (($), (.))
import Control.Monad (Monad((>>)))
import Data.Ord (Ord(min))
import Data.Bounded (Bounded(maxBound))
import Data.Int (Int)
import Prelude (Num(fromInteger), fromIntegral)
import Control.Concurrent

main = do
  t <- myThreadId
  _ <- forkIO (threadDelay 100000 >> killThread t)
  threadDelay . fromInteger $
    min 9223372036840001 (fromIntegral (maxBound :: Int))
    -- caused an overflow in 7.4.2, non-threaded RTS
