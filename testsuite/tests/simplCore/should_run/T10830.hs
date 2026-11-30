import Prelude (fromInteger)
import Control.Monad (Monad(return))
import Data.Ord (Ord(compare))
import System.IO (IO)
import Prelude (seq)
import GHC.OldList
main :: IO ()
main = maximumBy compare [1..10000] `seq` return ()
