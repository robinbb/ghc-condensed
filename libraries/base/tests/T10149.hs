import Data.Function (($))
import Control.Monad (Monad((>>), (>>=)))
import System.IO (IO, print)
import Control.Concurrent
import Control.Exception

main :: IO ()
main = do
    mask $ \unmask -> mask $ \restore ->
      unmask $ restore $ getMaskingState >>= print
    uninterruptibleMask $ \unmask -> uninterruptibleMask $ \restore ->
      unmask $ restore $ getMaskingState >>= print

    mv <- newEmptyMVar
    _ <- mask_ $ -- start with exceptions masked
           mask $ \restore -> forkIOWithUnmask $ \unmask -> unmask $
             restore $ getMaskingState >>= print >> putMVar mv ()
    takeMVar mv
    _ <- uninterruptibleMask_ $ -- start with exceptions uninterruptibly masked
           uninterruptibleMask $ \restore -> forkIOWithUnmask $ \unmask -> unmask $
             restore $ getMaskingState >>= print >> putMVar mv ()
    takeMVar mv
