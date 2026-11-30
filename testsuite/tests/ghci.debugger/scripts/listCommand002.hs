import Control.Monad ((>>))
import System.IO (putStrLn)
import System.Directory

main = do
  setCurrentDirectory ".."
  putStrLn "Hello World"