import Prelude (fromInteger, maybe, error)
import Data.List (reverse)
import Data.Function (($))
import Control.Concurrent
import Control.Monad
import Control.Exception
import qualified Data.List.NonEmpty as NE

-- caused an assertion failure with -debug in 7.0.1 (#4813)

main = do
   m <- newEmptyMVar
   ts <- replicateM 100 $ mask_ $ forkIO $ threadDelay 100000; putMVar m ()
   mapM_ killThread (reverse (maybe (error "init: empty list") NE.init (NE.nonEmpty ts)))
   takeMVar m
