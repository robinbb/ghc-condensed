import Control.Monad ((>>), (>>=))
import Prelude (fromInteger)
import Data.Maybe (Maybe(Nothing))
import Data.Function (flip, ($))
import System.IO (IO, putStrLn)
import Control.Concurrent
import System.Posix.Signals

main :: IO ()
main = do
    _ <- flip (installHandler sig) Nothing $ Catch $
        putStrLn $ "Received my signal"
    raiseSignal sig
    threadDelay 100000
  where
    sig = sigUSR2
