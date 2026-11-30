import Control.Monad ((>>))
import Prelude (fromInteger)
import Data.Function (($))
import System.IO (getLine, putStrLn)
import Control.Concurrent

main = do
  forkIO $ do threadDelay  100000; putStrLn "child"
  getLine
  putStrLn "parent"
