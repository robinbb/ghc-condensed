import Data.Bounded (Bounded(maxBound))
import System.IO (IO)
import Control.Concurrent

main :: IO ()
main = threadDelay maxBound
