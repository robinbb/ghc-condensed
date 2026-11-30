import Control.Monad ((>>))
import Data.Function (($))
import Data.String (String)
import Text.Read (read)
import System.IO (IO, print)
import Prelude (Double)
main :: IO ()
main = do
  print $ r "1E100000"
  print $ r "1E100000000"
  print $ r "1E100000000000"
  print $ r "1E100000000000000"
  print $ r "1E100000000000000000"
  print $ r "1E100000000000000000000"

r :: String -> Double
r = read
