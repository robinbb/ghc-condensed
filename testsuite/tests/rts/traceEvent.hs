import Control.Monad ((>>))
import Prelude (fromInteger)
import Data.List (length, replicate)
import Data.Function (($), (.))
import Data.Bounded (Bounded(maxBound))
import Data.Int (Int)
import Text.Show (Show(show))
import System.IO (putStrLn)
import Prelude (Num((+)), fromIntegral)
import Data.Word
import Debug.Trace

main = do
  traceEventIO "testing"
  traceEventIO "%s" -- see #3874
  traceEventIO $ replicate (maxSize + 1) 'A'
  putStrLn $ traceEvent "one" "two"
  putStrLn $ traceEventWith (show . length) "three"

maxSize :: Int
maxSize = fromIntegral (maxBound :: Word16)
