import Control.Monad ((>>))
import Data.Function (($))
import Control.Monad (Monad(return))
import System.IO (IO)
main :: IO ()
main = do
  return $ let a = "hello" in a
  return ()
