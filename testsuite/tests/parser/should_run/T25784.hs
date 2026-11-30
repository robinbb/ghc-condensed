
import Control.Monad ((>>))
import Data.List ((++))
import Data.Function (($))
import Data.String (String)
import Text.Show (Show(show))
import System.IO (IO, putStrLn)
main :: IO ()
main = do
  checkEqual "\65\  \0" "A0"
  checkEqual
    """
      a
    \
    \  b
    """
    "  a\n  b"

checkEqual :: String -> String -> IO ()
checkEqual actual expected = do
  putStrLn $ "Expected: " ++ show expected
  putStrLn $ "Actual:   " ++ show actual
  putStrLn "========================================"
