import Control.Monad ((>>), (>>=))
import Prelude (fromInteger)
import Data.List (all, and, map)
import Data.Bool (Bool)
import Data.Function (($))
import Data.Ord (Ord((<)))
import Data.Int (Int)
import System.IO (IO, print)
import Data.IORef

foo :: Int -> Bool
foo n = all (<10000000) [1..n]

bar :: Int -> Bool
bar n = and $ map (<10000000) [1..n]

main :: IO ()
main = do
  ref <- newIORef 1000000
  val <- readIORef ref
  print $ foo val
  print $ bar val
