import Control.Monad ((>>=))
import Prelude (fromInteger)
import Data.List (length)
import Data.Function (($))
import Data.Int (Int)
import System.IO (IO, print)
import Data.IORef

main :: IO ()
main = do
  ref <- newIORef 10000
  n <- readIORef ref
  print $ length $ [0::Int, 2 .. n]
