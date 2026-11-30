
import Control.Monad ((>>))
import Data.String (String)
import Text.Read (reads)
import System.IO (IO, print)
import Prelude (Double)
main :: IO ()
main = do f "Infinity"
          f "-Infinity"
          f "  -  Infinity  "
          f "NaN"
          f "-NaN"
          f "  -  NaN  "

f :: String -> IO ()
f str = print (reads str :: [(Double, String)])
