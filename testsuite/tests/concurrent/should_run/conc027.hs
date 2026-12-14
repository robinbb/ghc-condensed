
import Control.Monad ((>>=))
import Prelude (fromInteger)
import Control.Monad (Monad((>>)), sequence_)
import Control.Concurrent

main = do
  m <- newEmptyMVar
  end <- newEmptyMVar
  _ <- forkIO (sequence_ [ putMVar m () | _ <- [1 .. 10000] ])
  _ <- forkIO (sequence_ [ takeMVar m   | _ <- [1 .. 10000] ] >> putMVar end ())
  takeMVar end
